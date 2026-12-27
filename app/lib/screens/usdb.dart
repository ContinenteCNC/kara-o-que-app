import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api.dart';
import '../src/rust/api/prepare.dart';
import '../src/rust/api/settings.dart';
import '../src/rust/api/usdb.dart';
import '../texts.dart';
import '../theme.dart';
import '../widgets.dart';
import 'uvr_setup.dart';
import '../src/rust/api/usdb_queue.dart';
import 'add_songs.dart' show issueText, prepRowOf, prepRowText;
import 'online.dart' show PasswordField, fieldDecoration;

/// Baixando o `.txt`: a contagem do site, se houver.
String waitText(int? seconds) =>
    seconds == null ? tr.usdbTxtDownloading : tr.usdbSiteWait('$seconds');

/// O que a fila está fazendo agora, em uma linha; `null` = nada em andamento.
String? queueNow(UsdbQueue q, PrepStatus? prep) {
  PrepRow? row(UsdbItem i) => i.state == UsdbItemState.preparing
      ? switch (prepRowOf(prep, i.file)) {
          final r? when r.state == PrepState.working => r,
          _ => null,
        }
      : null;
  // A separação é o que mais demora: ela aparece primeiro; senão, um download.
  final now =
      q.items.where((i) => row(i)?.step == PrepStep.separating).firstOrNull ??
      q.items.where((i) => row(i) != null).firstOrNull ??
      q.items.where((i) => i.state == UsdbItemState.downloading).firstOrNull;
  if (now == null) return null;
  final r = row(now);
  return '${now.title}: ${r == null ? waitText(now.wait) : prepRowText(r)}';
}

/// Buscar no USDB e baixar o `.txt` para a pasta de entrada, como uma pessoa faria no site: uma busca quando ela
/// pede, um download por música escolhida. O Rust espera no mínimo 1 s entre pedidos.
class UsdbScreen extends StatefulWidget {
  const UsdbScreen({super.key, required this.english, this.confirm});

  /// Nome da pasta de entrada ("To download"), como na tela de adicionar músicas.
  final bool english;

  /// Antes do primeiro preparo automático: o aviso de direitos e as ferramentas da primeira vez, como no botão
  /// Preparar. `false` = a pessoa não aceitou (as músicas baixam e ficam esperando).
  final Future<bool> Function(Inbox inbox)? confirm;

  @override
  State<UsdbScreen> createState() => _UsdbScreenState();
}

class _UsdbScreenState extends State<UsdbScreen> {
  UsdbState? _state;
  Object? _error;

  /// Uma operação em andamento: o texto dela.
  String? _busy;

  final _user = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  String? _loginError;

  final _artist = TextEditingController();
  final _title = TextEditingController();

  /// Os outros campos do formulário de busca do site.
  final _edition = TextEditingController();
  final _language = TextEditingController();
  final _genre = TextEditingController();
  final _year = TextEditingController();
  final _creator = TextEditingController();
  bool _moreOptions = false;
  UsdbOrder? _order;
  bool _descending = false;
  int _perPage = 100;
  bool _golden = false;
  bool _checked = false;

  /// A página mostrada (a partir de 0).
  int _page = 0;
  List<UsdbSong>? _hits;
  String? _searchError;

  /// A fila do USDB (do programa inteiro; continua fora desta tela).
  UsdbQueue? _queue;
  PrepStatus? _prep;

  /// A lista da fila aberta. Começa recolhida, para sobrar espaço para a busca (pedido do dono).
  bool _queueOpen = false;
  Timer? _timer;

  /// "Preparar automaticamente depois de baixar do USDB" (Configurações).
  bool _auto = false;

  /// O aviso e as ferramentas já foram confirmados nesta visita.
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _start();
    _password.addListener(_passwordTyped);
    HardwareKeyboard.instance.addHandler(_escape);
    _poll();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => _poll());
    _readAuto();
  }

  void _poll() {
    if (!mounted) return;
    setState(() {
      _queue = usdbQueue();
      _prep = prepStatus();
    });
  }

  Future<void> _readAuto() async {
    try {
      final s = await settings();
      if (mounted) setState(() => _auto = s.usdbAutoPrepare);
    } catch (_) {
      // Sem configurações legíveis: vale o padrão (ligado), que o Rust também usa.
      if (mounted) setState(() => _auto = true);
    }
  }

  /// Esc volta de qualquer ponto da tela. Um atalho preso a um widget perde a tecla quando o foco cai fora dele
  /// (a linha clicada fica desativada durante o download e o foco vai para a rota).
  bool _escape(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    _back();
    return true;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_escape);
    _timer?.cancel();
    for (final c in [_user, _password, ..._fields.map((f) => f.$1)]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Na caixa de senha quando a senha está no cofre (ideia do Bruno): só pontos, nunca a senha de verdade. Caracteres
  /// invisíveis, que ninguém digita; mexeu na caixa, vale o que a pessoa digitar.
  static const _savedMark = '\u200b\u200b\u200b\u200b\u200b\u200b\u200b\u200b';

  bool get _usesSaved =>
      _password.text == _savedMark && _user.text.trim() == _state?.savedUser;

  Future<void> _refresh() async {
    final s = await usdbState();
    if (!mounted) return;
    setState(() {
      _state = s;
      if (_user.text.isEmpty) _user.text = s.savedUser ?? '';
      final saved = s.savedUser != null && _user.text.trim() == s.savedUser;
      if (saved && _password.text.isEmpty) _password.text = _savedMark;
      if (!saved && _password.text == _savedMark) _password.clear();
    });
  }

  /// Digitou por cima dos pontos da senha guardada: fica só o que a pessoa digitou.
  void _passwordTyped() {
    final t = _password.text;
    // O olho da caixa depende de a senha guardada estar nela.
    if (mounted) setState(() {});
    if (t != _savedMark && t.contains('\u200b')) {
      _password.value = TextEditingValue(
        text: t.replaceAll('\u200b', ''),
        selection: TextSelection.collapsed(
          offset: t.replaceAll('\u200b', '').length,
        ),
      );
    }
  }

  /// Não entra sozinho (pedido do Bruno): a tela abre com usuário e a senha guardada em pontos, e espera o Entrar,
  /// para dar a chance de trocar de conta.
  Future<void> _start() async {
    try {
      await _refresh();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _run(String what, Future<void> Function() job) async {
    if (_busy != null) return;
    setState(() => _busy = what);
    try {
      await job();
    } finally {
      if (mounted) setState(() => _busy = null);
      await _refresh();
    }
  }

  Future<void> _signIn() => _run(tr.usdbSigningIn, () async {
    _loginError = null;
    try {
      if (_usesSaved) {
        await usdbLoginSaved();
        return;
      }
      await usdbLogin(
        user: _user.text,
        // Os pontos da senha guardada não são senha (trocou o usuário: precisa digitar).
        password: _password.text == _savedMark ? '' : _password.text,
        remember: _remember,
      );
      _password.clear();
    } catch (e) {
      final (title, detail) = problemText(e);
      _loginError = '$title. $detail';
    }
  });

  Future<void> _signOut({required bool forget}) async {
    await usdbLogout(forget: forget);
    setState(() => _hits = null);
    await _refresh();
  }

  Future<void> _register() async {
    final done = await showDialog<UsdbRegistered>(
      context: context,
      builder: (_) => _Register(remember: _remember),
    );
    if (done == null || !mounted) return;
    tell(
      context,
      done == UsdbRegistered.loggedIn
          ? tr.usdbAccountCreated
          : tr.usdbCheckMail,
    );
    await _refresh();
  }

  /// Os campos de texto da busca, na ordem do site.
  List<(TextEditingController, String)> get _fields => [
    (_artist, tr.usdbArtist),
    (_title, tr.usdbTitle),
    (_edition, tr.usdbEdition),
    (_language, tr.usdbLanguage),
    (_genre, tr.usdbGenre),
    (_year, tr.usdbYear),
    (_creator, tr.usdbCreator),
  ];

  /// Busca nova (página 1) ou outra página da mesma busca. Um pedido ao site por vez, só quando a pessoa pede.
  Future<void> _search({int page = 0}) async {
    // Pelo menos um campo: nada de listar o site inteiro.
    if (_fields.every((f) => f.$1.text.trim().isEmpty)) {
      setState(() => _searchError = tr.usdbFillSearch);
      return;
    }
    await _run(tr.usdbSearching, () async {
      _searchError = null;
      try {
        _hits = await usdbSearch(
          query: UsdbQuery(
            artist: _artist.text,
            title: _title.text,
            edition: _edition.text,
            language: _language.text,
            genre: _genre.text,
            year: _year.text,
            creator: _creator.text,
            order: _order,
            descending: _descending,
            perPage: _perPage,
            page: page,
            golden: _golden,
            checked: _checked,
          ),
        );
        _page = page;
      } catch (e) {
        final (title, detail) = problemText(e);
        _searchError = '$title. $detail';
      }
    });
  }

  /// A música entra na fila do USDB: o `.txt` baixa um por vez e, com o preparo automático, segue para o preparo.
  Future<void> _download(UsdbSong s) async {
    if (_item(s.id) case final i? when i.state != UsdbItemState.failed) return;
    if (_item(s.id) == null && s.have == UsdbHave.yes) return;
    if (_auto && !_confirmed && widget.confirm != null) {
      try {
        final box = await inbox(english: widget.english);
        if (!box.noticeSeen || box.toolsMissing || box.modelMissing) {
          if (!mounted) return;
          _confirmed = await widget.confirm!(box);
        } else {
          _confirmed = true;
        }
      } catch (_) {
        // A pasta de entrada não pôde ser lida: a fila diz o que houve.
      }
    }
    await usdbEnqueue(song: s, english: widget.english, prepare: false);
    _poll();
  }

  UsdbItem? _item(int id) => _queue?.items.where((i) => i.id == id).firstOrNull;

  /// `true` = a pessoa quer preparar já as músicas baixadas.
  void _back({bool prepare = false}) => Navigator.pop(context, prepare);

  @override
  Widget build(BuildContext context) {
    final state = _state;
    Widget body;
    if (_error case final error?) {
      final (title, detail) = problemText(error);
      body = Notice(title, detail: detail);
    } else if (state == null) {
      body = const SizedBox.expand();
    } else if (state.mode == UsdbMode.off) {
      body = Notice(tr.errUsdbOff, detail: tr.errUsdbOffDo);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr.usdbSearch, style: sora(36, FontWeight.w800)),
              ),
              if (state.user case final user?) ...[
                Text(
                  tr.usdbSignedIn(user),
                  style: inter(14, color: Palco.secondary),
                ),
                const SizedBox(width: 12),
                StageButton(
                  tr.usdbSignOut,
                  onPressed: _busy != null
                      ? null
                      : () => _signOut(forget: false),
                ),
                const SizedBox(width: 8),
                StageButton(
                  tr.usdbForget,
                  onPressed: _busy != null
                      ? null
                      : () => _signOut(forget: true),
                ),
              ],
            ],
          ),
          if (state.mode == UsdbMode.demo)
            Text(
              tr.usdbDemo,
              style: inter(14, weight: FontWeight.w600, color: Palco.amber),
            ),
          if (_busy case final busy?)
            Row(
              spacing: 10,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Palco.coral,
                  ),
                ),
                Text(busy, style: inter(14, color: Palco.secondary)),
              ],
            ),
          Expanded(child: state.user == null ? _login() : _finder()),
        ],
      );
    }
    // Scaffold próprio: os avisos (baixada, pronta para cantar) aparecem nesta tela e não na de baixo.
    return Scaffold(
      backgroundColor: Palco.background,
      body: StagePage(
        keys: [
          if (state?.user != null) ('Enter', tr.usdbFind),
          ('Esc', tr.keyBack),
        ],
        taps: {if (_busy == null) 'Enter': _search},
        child: body,
      ),
    );
  }

  Widget _login() => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 460,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(tr.usdbIntro, style: inter(15, color: Palco.secondary)),
          TextField(
            controller: _user,
            autofocus: true,
            autocorrect: false,
            decoration: fieldDecoration(tr.usdbUser),
          ),
          PasswordField(
            controller: _password,
            decoration: fieldDecoration(tr.usdbPassword, error: _loginError),
            onSubmitted: _signIn,
            canReveal: !_usesSaved,
            cannotRevealTip: tr.usdbSavedNoReveal,
          ),
          if (_usesSaved)
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  tr.usdbSavedPassword,
                  style: inter(13, color: Palco.secondary),
                ),
                TextButton(
                  onPressed: _busy != null
                      ? null
                      : () async {
                          await usdbLogout(forget: true);
                          _password.clear();
                          await _refresh();
                        },
                  child: Text(
                    tr.usdbForgetSaved,
                    style: inter(13, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          CheckboxListTile(
            value: _remember,
            onChanged: (v) => setState(() => _remember = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Palco.coral,
            title: Text(tr.usdbRemember, style: inter(15)),
            subtitle: Text(
              tr.usdbRememberHint,
              style: inter(13, color: Palco.secondary),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              StageButton(
                tr.usdbSignIn,
                primary: true,
                onPressed: _busy != null ? null : _signIn,
              ),
              StageButton(
                tr.usdbCreate,
                icon: Icons.person_add_alt_rounded,
                onPressed: _busy != null ? null : _register,
              ),
              StageButton(
                tr.usdbOpenRegister,
                icon: Icons.open_in_new_rounded,
                onPressed: () => openSite(which: Site.usdbRegister),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _finder() {
    final hits = _hits;
    Widget field(TextEditingController c, String label, {bool focus = false}) =>
        TextField(
          controller: c,
          autofocus: focus,
          decoration: fieldDecoration(label),
          onSubmitted: (_) => _search(),
        );
    // O texto também marca a caixa.
    Widget check(String label, bool value, void Function(bool) set) => InkWell(
      onTap: () => setState(() => set(!value)),
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: value,
            activeColor: Palco.coral,
            onChanged: (v) => setState(() => set(v ?? false)),
          ),
          Text(label, style: inter(14)),
          const SizedBox(width: 6),
        ],
      ),
    );
    Widget dropdown<T>(
      T value,
      List<(T, String)> options,
      void Function(T) set,
    ) => DropdownButton<T>(
      value: value,
      dropdownColor: Palco.raised,
      style: inter(14),
      underline: const SizedBox.shrink(),
      items: [
        for (final (v, label) in options)
          DropdownMenuItem(value: v, child: Text(label)),
      ],
      onChanged: (v) => setState(() => set(v as T)),
    );
    final orders = <(UsdbOrder?, String)>[
      (null, tr.usdbOrderDefault),
      (UsdbOrder.date, tr.usdbOrderDate),
      (UsdbOrder.artist, tr.usdbArtist),
      (UsdbOrder.title, tr.usdbTitle),
      (UsdbOrder.genre, tr.usdbGenre),
      (UsdbOrder.year, tr.usdbYear),
      (UsdbOrder.edition, tr.usdbEdition),
      (UsdbOrder.golden, tr.usdbOrderGolden),
      (UsdbOrder.language, tr.usdbLanguage),
      (UsdbOrder.creator, tr.usdbCreator),
      (UsdbOrder.rating, tr.usdbOrderRating),
      (UsdbOrder.views, tr.usdbOrderViews),
      (UsdbOrder.lastChange, tr.usdbOrderLastChange),
    ];
    final more = hits != null && hits.length >= _perPage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: field(_artist, tr.usdbArtist, focus: true)),
            Expanded(child: field(_title, tr.usdbTitle)),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StageButton(
                tr.usdbFind,
                primary: true,
                icon: Icons.search_rounded,
                onPressed: _busy != null ? null : _search,
              ),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: () => setState(() => _moreOptions = !_moreOptions),
          icon: Icon(
            _moreOptions
                ? Icons.expand_less_rounded
                : Icons.expand_more_rounded,
          ),
          label: Text(
            _moreOptions ? tr.usdbFewerOptions : tr.usdbMoreOptions,
            style: inter(14, weight: FontWeight.w600),
          ),
        ),
        if (_moreOptions) ...[
          Row(
            spacing: 12,
            children: [
              for (final (c, label) in _fields.skip(2))
                Expanded(child: field(c, label)),
            ],
          ),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(tr.usdbSortBy, style: inter(14, color: Palco.secondary)),
              dropdown(_order, orders, (v) => _order = v),
              dropdown(_descending, [
                (false, tr.usdbAscending),
                (true, tr.usdbDescending),
              ], (v) => _descending = v),
              Text(tr.usdbPerPage, style: inter(14, color: Palco.secondary)),
              dropdown(_perPage, [
                for (final n in [30, 50, 100]) (n, '$n'),
              ], (v) => _perPage = v),
              check(tr.usdbOnlyGolden, _golden, (v) => _golden = v),
              check(tr.usdbOnlyChecked, _checked, (v) => _checked = v),
            ],
          ),
        ],
        if (_queue?.items.isNotEmpty ?? false) _queueBox(),
        if (_searchError case final e?)
          Text(
            e,
            style: inter(14, weight: FontWeight.w600, color: Palco.bad),
          ),
        if (hits != null)
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  hits.isEmpty
                      ? tr.usdbNoResults
                      : [
                          tr.usdbResults('${hits.length}'),
                          if (_page > 0 || more) tr.usdbPage('${_page + 1}'),
                        ].join(' · '),
                  style: inter(14, color: Palco.secondary),
                ),
              ),
              if (_page > 0)
                StageButton(
                  tr.usdbPrevPage,
                  icon: Icons.chevron_left_rounded,
                  onPressed: _busy != null
                      ? null
                      : () => _search(page: _page - 1),
                ),
              if (more)
                StageButton(
                  tr.usdbNextPage,
                  icon: Icons.chevron_right_rounded,
                  onPressed: _busy != null
                      ? null
                      : () => _search(page: _page + 1),
                ),
            ],
          ),
        if (hits != null)
          Expanded(
            child: ListView.builder(
              itemCount: hits.length,
              itemBuilder: (_, i) => _hit(hits[i]),
            ),
          ),
      ],
    );
  }

  /// A fila do USDB: cada música escolhida, com a etapa em que está.
  Widget _queueBox() {
    final q = _queue!;
    final prep = _prep;
    final downloadedOnly = q.items
        .where((i) => i.state == UsdbItemState.downloaded)
        .length;
    final active = q.items.any(
      (i) => switch (i.state) {
        UsdbItemState.waiting ||
        UsdbItemState.downloading ||
        UsdbItemState.waitingPrep ||
        UsdbItemState.preparing => true,
        _ => false,
      },
    );
    final stopped = q.paused || q.blocked != null;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: _queueOpen ? 12 : 4,
      ),
      constraints: const BoxConstraints(maxHeight: 240),
      decoration: BoxDecoration(
        color: Palco.raised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palco.turquoise.withValues(alpha: .5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(child: _queueHeader(q, prep)),
              if (active && !stopped)
                StageButton(
                  tr.stopPreparing,
                  icon: Icons.stop_rounded,
                  onPressed: () {
                    usdbQueuePause();
                    _poll();
                  },
                ),
              if (active && stopped)
                StageButton(
                  tr.usdbQueueContinue,
                  primary: true,
                  icon: Icons.play_arrow_rounded,
                  onPressed: () async {
                    await usdbQueueResume(english: widget.english);
                    _poll();
                  },
                ),
              if (downloadedOnly > 0)
                StageButton(
                  tr.usdbPrepareNow,
                  primary: true,
                  icon: Icons.download_rounded,
                  onPressed: () => _back(prepare: true),
                ),
              if (!active)
                StageButton(
                  tr.usdbQueueClear,
                  onPressed: () {
                    usdbQueueClear();
                    _poll();
                  },
                ),
            ],
          ),
          if (_queueOpen && q.items.any((i) => (i.wait ?? 0) > 0))
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(tr.usdbWaitHint, style: inter(13, color: Palco.secondary)),
                InkWell(
                  onTap: () => openSite(which: Site.usdb),
                  child: Text(
                    'usdb.animux.de',
                    style: inter(
                      13,
                      weight: FontWeight.w600,
                      color: Palco.turquoise,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          if (q.blocked case final e?)
            Text(
              _failure(e),
              style: inter(14, weight: FontWeight.w600, color: Palco.bad),
            )
          else if (q.paused && active)
            Text(tr.usdbQueuePaused, style: inter(14, color: Palco.amber)),
          if (needsUvr(q.blocked))
            UvrButton(
              onDone: () async {
                await usdbQueueResume(english: widget.english);
                _poll();
              },
            ),
          if (prep?.failure case final f? when !(prep?.running ?? true))
            Text(
              _failure(f),
              style: inter(14, weight: FontWeight.w600, color: Palco.bad),
            ),
          if (_queueOpen)
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [for (final i in q.items) _queueRow(i, prep)],
              ),
            ),
        ],
      ),
    );
  }

  /// Abre e recolhe a lista. Recolhida, resume a fila em uma linha.
  Widget _queueHeader(UsdbQueue q, PrepStatus? prep) {
    int count(UsdbItemState s) => q.items.where((i) => i.state == s).length;
    final failed = count(UsdbItemState.failed);
    return Tooltip(
      message: _queueOpen ? tr.usdbQueueHide : tr.usdbQueueShow,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _queueOpen = !_queueOpen),
        child: SizedBox(
          height: 48,
          child: Row(
            spacing: 10,
            children: [
              Icon(
                _queueOpen
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: Palco.coral,
              ),
              Text(
                tr.usdbQueueTitle,
                style: inter(15, weight: FontWeight.w700),
              ),
              if (!_queueOpen) ...[
                Text(
                  tr.usdbQueueReady(
                    '${count(UsdbItemState.ready)}',
                    '${q.items.length}',
                  ),
                  style: inter(14, color: Palco.secondary),
                ),
                if (failed > 0)
                  Text(
                    tr.usdbQueueFailed('$failed'),
                    style: inter(14, color: Palco.bad),
                  ),
                Expanded(
                  child: Text(
                    queueNow(q, prep) ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: inter(14, color: Palco.turquoise),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _queueRow(UsdbItem i, PrepStatus? prep) {
    final (text, color, working) = switch (i.state) {
      UsdbItemState.waiting => (tr.usdbQueued, Palco.secondary, false),
      UsdbItemState.downloading => (waitText(i.wait), Palco.turquoise, true),
      UsdbItemState.downloaded => (tr.usdbDownloadedOnly, Palco.text, false),
      UsdbItemState.waitingPrep => (tr.prepWaiting, Palco.secondary, false),
      UsdbItemState.preparing => switch (prepRowOf(prep, i.file)) {
        final r? when r.state == PrepState.working => (
          prepRowText(r),
          Palco.turquoise,
          true,
        ),
        final r? => (prepRowText(r), Palco.secondary, false),
        null => (tr.prepWaiting, Palco.secondary, false),
      },
      UsdbItemState.ready => (tr.usdbSingReady, Palco.good, false),
      UsdbItemState.failed => (_why(i), Palco.bad, false),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: working
                ? const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Palco.turquoise,
                  )
                : Icon(Icons.circle, size: 10, color: color),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${i.artist} - ${i.title}',
              overflow: TextOverflow.ellipsis,
              style: inter(14),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: inter(14, color: color),
            ),
          ),
        ],
      ),
    );
  }

  String _why(UsdbItem i) {
    if (i.issue case final issue?) return issueText(issue);
    if (i.error case final e?) return _failure(e);
    return '';
  }

  String _failure(AppError e) {
    final (title, detail) = problemText(e);
    return '$title. $detail';
  }

  Widget _hit(UsdbSong s) {
    final item = _item(s.id);
    final queued = item != null && item.state != UsdbItemState.failed;
    // Já baixada (mesmo número no USDB) e ainda no PC: não baixa de novo. Na fila, vale o que a fila diz.
    final have = item == null && s.have == UsdbHave.yes;
    final sameName = item == null && s.have == UsdbHave.sameName;
    return ListTile(
      onTap: queued || have || _busy != null ? null : () => _download(s),
      title: Text(s.title, style: inter(16, weight: FontWeight.w700)),
      subtitle: Text(
        [s.artist, ...s.extra.where((e) => e.isNotEmpty)].join(' · '),
        style: inter(13, color: Palco.secondary),
      ),
      trailing: queued || have
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(
                  have ? Icons.library_music_rounded : Icons.check_rounded,
                  color: Palco.good,
                  size: 18,
                ),
                Text(
                  have
                      ? tr.usdbHave
                      : item!.state == UsdbItemState.ready
                      ? tr.usdbSingReady
                      : tr.usdbDownloadedMark,
                  style: inter(13, color: Palco.good),
                ),
              ],
            )
          : sameName
          ? Tooltip(
              message: tr.usdbSameNameTip,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Palco.amber,
                    size: 18,
                  ),
                  Text(tr.usdbSameName, style: inter(13, color: Palco.amber)),
                  const Icon(Icons.download_rounded, color: Palco.secondary),
                ],
              ),
            )
          : const Icon(Icons.download_rounded, color: Palco.secondary),
    );
  }
}

/// Criar conta no USDB: primeiro o termo de licença (o botão de aceitar espera 5 s, como no site), depois os dados.
/// Nada do que a pessoa digita é gravado, a não ser a senha no cofre se ela marcou "lembrar".
class _Register extends StatefulWidget {
  const _Register({required this.remember});

  final bool remember;

  @override
  State<_Register> createState() => _RegisterState();
}

class _RegisterState extends State<_Register> {
  int _wait = 5;
  Timer? _timer;
  bool _accepted = false;
  final _user = TextEditingController();
  final _mail = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_user, _mail, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    if (_password.text != _repeat.text) {
      setState(() => _error = tr.usdbPasswordsDiffer);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final done = await usdbRegister(
        user: _user.text,
        mail: _mail.text,
        password: _password.text,
        language: tr.localeName,
        remember: widget.remember,
      );
      if (mounted) Navigator.pop(context, done);
    } catch (e) {
      if (mounted) {
        final (title, detail) = problemText(e);
        setState(() {
          _busy = false;
          _error = '$title. $detail';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palco.surface,
    title: Text(
      _accepted ? tr.usdbCreate : tr.usdbLicenseTitle,
      style: sora(22, FontWeight.w700),
    ),
    content: SizedBox(width: 440, child: _accepted ? _form() : _license()),
    actions: [
      StageButton(tr.cancel, onPressed: () => Navigator.pop(context)),
      if (_accepted)
        StageButton(tr.usdbCreate, primary: true, onPressed: _busy ? null : _go)
      else
        StageButton(
          _wait > 0 ? tr.usdbAcceptWait('$_wait') : tr.usdbAccept,
          primary: true,
          onPressed: _wait > 0 ? null : () => setState(() => _accepted = true),
        ),
    ],
  );

  Widget _license() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Text(tr.usdbLicenseText, style: inter(15, color: Palco.secondary)),
      TextButton.icon(
        onPressed: () => openSite(which: Site.usdbRegister),
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        label: Text(tr.usdbLicenseRead),
      ),
    ],
  );

  Widget _form() => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      TextField(
        controller: _user,
        autofocus: true,
        autocorrect: false,
        decoration: fieldDecoration(tr.usdbUser),
      ),
      TextField(
        controller: _mail,
        keyboardType: TextInputType.emailAddress,
        decoration: fieldDecoration(tr.usdbEmail),
      ),
      PasswordField(
        controller: _password,
        decoration: fieldDecoration(tr.usdbPassword),
        onSubmitted: () {},
      ),
      PasswordField(
        controller: _repeat,
        decoration: fieldDecoration(tr.usdbRepeat, error: _error),
        onSubmitted: _go,
      ),
    ],
  );
}
