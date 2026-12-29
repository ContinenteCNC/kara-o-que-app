import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    as bridge
    show Int64List;
import 'package:supabase/supabase.dart';

import 'src/rust/api/online.dart' as local;
import 'src/rust/api/online.dart' show UploadStatus;
import 'src/rust/api.dart' show AppError;
import 'src/rust/api/share.dart' as sharing;

/// Projeto do ranking no Supabase. O endereço e a chave publicável são públicos por natureza (vão dentro
/// do app); quem protege os dados são as regras do banco. Um build pode trocar com --dart-define.
const supabaseUrl = String.fromEnvironment(
  'KOQ_SUPABASE_URL',
  defaultValue: 'https://cdlqlxqbwqsdftlctbpl.supabase.co',
);
const supabaseKey = String.fromEnvironment(
  'KOQ_SUPABASE_KEY',
  defaultValue: 'sb_publishable_r1aB365GsXgQH52H4BXeGA_J1V20ytc',
);

/// Onde o link do email de confirmação leva: a página de privacidade, que também diz "pode voltar ao
/// programa". O Supabase só aceita um endereço que esteja na lista dele (Authentication > URL
/// Configuration); fora dela, usa o Site URL. Ver `supabase/EMAIL.md`.
const confirmedPage = String.fromEnvironment(
  'KOQ_CONFIRMED_URL',
  defaultValue:
      'https://github.com/ContinenteCNC/kara-o-que-app/blob/main/PRIVACY.md',
);

/// O que pode dar errado na conta; a frase é escolhida na tela.
enum OnlineProblem {
  /// Sem internet ou o servidor não respondeu.
  offline,
  wrongLogin,
  emailNotConfirmed,
  usernameTaken,
  usernameInvalid,
  weakPassword,
  emailTaken,
  badEmail,
  tooMany,

  /// Código do email errado ou vencido ("Esqueci a senha").
  wrongCode,

  /// A senha nova é igual à atual.
  samePassword,

  /// Ouvir sessões: precisa entrar numa conta.
  noLogin,

  /// A pessoa já tem no placar uma nota igual ou melhor na música.
  notBest,

  /// A gravação da sessão não abre.
  noVoice,

  /// Acabou o espaço das sessões no servidor.
  full,

  /// Quem cantou retirou a sessão.
  gone,
  other,
}

class OnlineError implements Exception {
  const OnlineError(this.problem, [this.detail]);

  final OnlineProblem problem;
  final String? detail;

  @override
  String toString() => 'OnlineError($problem, $detail)';
}

class OnlineAccount {
  const OnlineAccount(this.id, this.username, this.email, [this.country]);

  final String id;
  final String username;
  final String email;

  /// País (ISO 3166-1, duas letras), para a bandeira no placar; `null` = não escolheu.
  final String? country;
}

class OnlinePlace {
  const OnlinePlace(
    this.username,
    this.points,
    this.tone,
    this.sungAt, [
    this.country,
    this.score,
    this.shared = false,
  ]);

  final String username;
  final int points;
  final int tone;
  final DateTime sungAt;

  /// País da conta (bandeira); `null` = sem país, ou servidor ainda sem a coluna.
  final String? country;

  /// Número da nota no servidor; `null` = servidor ainda sem as sessões compartilhadas.
  final int? score;

  /// Tem a voz de quem cantou: dá para ouvir.
  final bool shared;

  static OnlinePlace of(Map<String, dynamic> r) => OnlinePlace(
    r['username'] as String,
    (r['points'] as num).toInt(),
    (r['tone'] as num).toInt(),
    DateTime.parse(r['sung_at'] as String).toLocal(),
    _country(r['country']),
    (r['score_id'] as num?)?.toInt(),
    r['shared'] == true,
  );
}

/// A sessão de outra pessoa, já baixada e pronta para tocar.
class Heard {
  const Heard(this.session, this.songHash, [this.usdb]);

  final sharing.SharedSession session;

  /// Para achar a música na biblioteca.
  final String songHash;

  /// Número da música no USDB, se quem cantou a baixou de lá.
  final int? usdb;
}

/// Uma música no placar online, na lista "Geral".
class OnlineSong {
  const OnlineSong(
    this.hash,
    this.artist,
    this.title,
    this.singers,
    this.leader,
    this.points, [
    this.leaderCountry,
  ]);

  final String hash;
  final String artist;
  final String title;
  final int singers;

  /// 1º lugar: nome, nota e país.
  final String leader;
  final int points;
  final String? leaderCountry;
}

/// Código de país válido do servidor, ou `null`.
String? _country(Object? code) =>
    code is String && RegExp(r'^[A-Z]{2}$').hasMatch(code) ? code : null;

/// A posição de alguém numa música do placar online.
class OnlineRank {
  const OnlineRank(this.place, this.entry);

  final int place;
  final OnlinePlace entry;
}

/// Quem responde pelo placar online nos testes.
abstract interface class OnlineReader {
  Future<List<OnlineSong>> board();
  Future<List<OnlinePlace>> top(String songHash);
  Future<List<OnlineRank>> places(String songHash, List<String> names);
  Future<Heard> hear(int score);
  Future<void> withdraw(String account, int score);
  Future<Set<String>?> sharedTxts(String account);
  Future<void> shareTxt(String account, String songHash, String? txt);
  Future<String?> songTxt(String songHash);
}

/// Nome de usuário: 3 a 20 letras sem acento, números, `_`, `.` ou `-` (a mesma regra do banco).
final usernamePattern = RegExp(r'^[A-Za-z0-9_.-]{3,20}$');

/// Códigos de recusa da função `submit_session` (o `hint` do erro): a nota não vai mais.
const _refusals = {
  'chart',
  'version',
  'song',
  'rules',
  'notes',
  'practice',
  'points',
  'too_fast',
  'profile',
};

/// Uma conta que entrou neste PC: o cliente do Supabase com o login dela.
class _Login {
  _Login(this.db);

  final SupabaseClient db;
  OnlineAccount? account;
  StreamSubscription<AuthState>? watch;
}

/// As contas do placar online e a fila de envio. Conta é opcional: sem ela tudo funciona offline.
/// Várias pessoas podem entrar, cada uma na sua conta, no mesmo PC: cada conta tem o seu cliente, e o
/// token que renova o login fica no cofre do Windows (`saveToken`).
class Online {
  Online._();

  static final instance = Online._();

  /// Para o que não precisa de login: placar, nome livre, cadastro.
  SupabaseClient? _anon;

  /// Por conta (id do Supabase).
  final _logins = <String, _Login>{};

  /// Contas com login ativo neste PC.
  final accounts = ValueNotifier<List<OnlineAccount>>(const []);

  /// Notas esperando envio, por conta (também das contas sem login agora).
  final pending = ValueNotifier<Map<String, int>>(const {});

  /// O envio em andamento.
  Future<void>? _sending;

  /// Por que o servidor não aceitou cada sessão na última tentativa.
  final _why = <int, OnlineProblem>{};

  Timer? _timer;
  Timer? _emailTimer;

  bool get available => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  /// Nos testes: o placar sem servidor.
  @visibleForTesting
  OnlineReader? reader;

  static SupabaseClient _client() => SupabaseClient(
    supabaseUrl,
    supabaseKey,
    authOptions: const AuthClientOptions(
      authFlowType: AuthFlowType.implicit,
      autoRefreshToken: true,
    ),
  );

  SupabaseClient get _db => _anon ??= _client();

  /// A conta está com login neste PC?
  bool signedIn(String account) => _logins[account]?.account != null;

  void _publish() {
    accounts.value = [for (final l in _logins.values) ?l.account]
      ..sort(
        (a, b) => a.username.toLowerCase().compareTo(b.username.toLowerCase()),
      );
  }

  /// Um cliente novo que guarda no cofre cada token renovado da conta.
  _Login _watch(SupabaseClient db) {
    final login = _Login(db);
    login.watch = db.auth.onAuthStateChange.listen((e) {
      final s = e.session;
      final id = s?.user.id ?? login.account?.id;
      if (id == null) return;
      if (e.event == AuthChangeEvent.signedOut) {
        unawaited(local.saveToken(account: id, token: null));
      } else if (s != null && s.refreshToken != null) {
        unawaited(local.saveToken(account: id, token: s.refreshToken));
      }
    }, onError: (_) {});
    return login;
  }

  /// Ao abrir o programa: volta aos logins guardados e envia o que estiver na fila.
  Future<void> start() async {
    if (!available) return;
    await _migrate();
    await _resume();
    _timer ??= Timer.periodic(const Duration(minutes: 5), (_) async {
      await _resume();
      await refreshEmails();
      await flush();
    });
    unawaited(flush());
  }

  /// Até a 0.11.5 havia uma conta só, num arquivo: o login vai para o cofre e o arquivo sai.
  Future<void> _migrate() async {
    final saved = await local.savedLogin();
    if (saved == null) return;
    final login = _watch(_client());
    try {
      final r = await login.db.auth.recoverSession(saved);
      final token = r.session?.refreshToken;
      final user = r.session?.user;
      if (token != null && user != null) {
        await local.saveToken(account: user.id, token: token);
      }
      await local.saveLogin(session: null);
    } on AuthException catch (_) {
      // Login vencido: não serve mais.
      await local.saveLogin(session: null);
    } catch (_) {
      // Sem rede: tenta na próxima abertura.
    } finally {
      await login.watch?.cancel();
      await login.db.dispose();
    }
  }

  /// Entra de novo nas contas guardadas que ainda não entraram (ao abrir e quando a rede volta).
  Future<void> _resume() async {
    for (final saved in await local.savedLogins()) {
      if (signedIn(saved.account)) continue;
      final login = _logins[saved.account] ??= _watch(_client());
      try {
        await login.db.auth.setSession(saved.token);
        await _loadProfile(login);
      } on AuthException catch (e) {
        if (e is! AuthRetryableFetchException) {
          // Token revogado (saiu em outro lugar ou trocou a senha): precisa entrar de novo.
          await local.saveToken(account: saved.account, token: null);
          _logins.remove(saved.account);
        }
      } catch (_) {
        // Sem rede: tenta mais tarde.
      }
    }
    _publish();
    await refreshPending();
  }

  Future<OnlineAccount?> _loadProfile(_Login login) async {
    final user = login.db.auth.currentUser;
    if (user == null) return null;
    // Todas as colunas: um servidor ainda sem `country` responde do mesmo jeito.
    final row = await login.db
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    final name =
        row?['username'] as String? ??
        user.userMetadata?['username'] as String? ??
        '';
    final a = OnlineAccount(
      user.id,
      name,
      user.email ?? '',
      _country(row?['country']),
    );
    login.account = a;
    _logins[a.id] = login;
    final token = login.db.auth.currentSession?.refreshToken;
    if (token != null) await local.saveToken(account: a.id, token: token);
    return a;
  }

  /// Lê do servidor o email de cada conta: a troca só vale depois dos links, clicados fora do programa.
  Future<void> refreshEmails() async {
    var changed = false;
    for (final login in [..._logins.values]) {
      try {
        final email = (await login.db.auth.getUser()).user?.email;
        final a = login.account;
        if (a == null || email == null || email == a.email) continue;
        login.account = OnlineAccount(a.id, a.username, email, a.country);
        changed = true;
      } catch (_) {
        // Sem rede: fica o email que se conhecia.
      }
    }
    if (changed) _publish();
  }

  /// Depois de pedir a troca do email: confere a cada 10 s, por até 15 min, se os links já foram clicados.
  void _waitEmail(String account) {
    final before = _logins[account]?.account?.email;
    var left = 90;
    _emailTimer?.cancel();
    _emailTimer = Timer.periodic(const Duration(seconds: 10), (t) async {
      await refreshEmails();
      if (--left <= 0 || _logins[account]?.account?.email != before) t.cancel();
    });
  }

  /// Quantas notas esperam envio em cada conta ligada a um usuário deste PC.
  Future<void> refreshPending() async {
    final counts = <String, int>{};
    for (final a in await local.linkedAccounts()) {
      counts[a] = await local.pendingCount(account: a);
    }
    pending.value = counts;
  }

  /// O nome está livre? Confere no servidor.
  Future<bool> usernameAvailable(String name) => _guard(() async {
    final free = await _db.rpc('username_available', params: {'name': name});
    return free == true;
  });

  /// Cria a conta. Devolve a conta se já entrou; `null` = falta confirmar o email.
  /// [language] (das telas) escolhe o idioma do email de confirmação.
  Future<OnlineAccount?> signUp(
    String email,
    String password,
    String username, {
    String language = 'pt',
    String? country,
  }) => _guard(() async {
    if (!usernamePattern.hasMatch(username)) {
      throw const OnlineError(OnlineProblem.usernameInvalid);
    }
    if (!await usernameAvailable(username)) {
      throw const OnlineError(OnlineProblem.usernameTaken);
    }
    final login = _watch(_client());
    final r = await login.db.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: confirmedPage,
      // `lang` escolhe o idioma do email de confirmação (supabase/email/confirm-signup.html).
      data: {'username': username, 'lang': language, 'country': ?country},
    );
    if (r.session == null) {
      await login.watch?.cancel();
      return null;
    }
    final a = await _loadProfile(login);
    _publish();
    return a;
  });

  /// Troca o país da conta [account] (com login); `null` tira a bandeira.
  Future<void> setCountry(String account, String? country) => _guard(() async {
    final login = _logins[account];
    final a = login?.account;
    if (login == null || a == null) {
      throw const OnlineError(OnlineProblem.other);
    }
    await login.db.rpc('set_country', params: {'code': country});
    login.account = OnlineAccount(a.id, a.username, a.email, country);
    _publish();
  });

  // ---------------------------------------------------------------- editar a conta

  /// Confere a senha de [account] num cliente à parte, que já serve para a mudança (um login recente evita
  /// o pedido de "reautenticar" do Supabase). Devolve o cliente com login; quem chama fecha com [_drop].
  Future<SupabaseClient> _probe(String account, String password) async {
    // O email pode ter mudado pelos links desde que se entrou.
    await refreshEmails();
    final a = _logins[account]?.account;
    if (a == null) throw const OnlineError(OnlineProblem.other);
    final probe = _client();
    try {
      await probe.auth.signInWithPassword(email: a.email, password: password);
    } catch (_) {
      await probe.dispose();
      rethrow;
    }
    return probe;
  }

  /// Sai só do cliente à parte (os outros logins da conta continuam) e o libera.
  Future<void> _drop(SupabaseClient probe) async {
    try {
      await probe.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    await probe.dispose();
  }

  /// Troca a senha, pedindo a atual.
  Future<void> changePassword(String account, String current, String fresh) =>
      _guard(() async {
        final probe = await _probe(account, current);
        try {
          await probe.auth.updateUser(UserAttributes(password: fresh));
        } finally {
          await _drop(probe);
        }
      });

  /// Pede a troca do email, com a senha. Só vale depois do link no email novo (e no atual, se o Supabase
  /// pedir os dois); até lá a conta continua no email antigo.
  Future<void> changeEmail(String account, String password, String email) =>
      _guard(() async {
        final probe = await _probe(account, password);
        try {
          await probe.auth.updateUser(
            UserAttributes(email: email.trim()),
            emailRedirectTo: confirmedPage,
          );
        } finally {
          await _drop(probe);
        }
        _waitEmail(account);
      });

  /// Troca o nome de usuário (o placar passa a mostrar o novo, também nas notas antigas).
  Future<void> changeUsername(String account, String name) => _guard(() async {
    final login = _logins[account];
    final a = login?.account;
    if (login == null || a == null) {
      throw const OnlineError(OnlineProblem.other);
    }
    if (!usernamePattern.hasMatch(name)) {
      throw const OnlineError(OnlineProblem.usernameInvalid);
    }
    await login.db.rpc('set_username', params: {'name': name});
    login.account = OnlineAccount(a.id, name, a.email, a.country);
    _publish();
  });

  /// Exclui a conta, com a senha: login, perfil e todas as notas do placar online. Depois sai dela neste PC.
  Future<void> deleteAccount(String account, String password) =>
      _guard(() async {
        final probe = await _probe(account, password);
        try {
          await _deleteSessions(probe, account);
          await probe.rpc('delete_account');
        } finally {
          await probe.dispose();
        }
        final login = _logins.remove(account);
        await login?.watch?.cancel();
        await login?.db.dispose();
        await local.saveToken(account: account, token: null);
        _publish();
      });

  /// "Esqueci a senha": o Supabase manda um código para o email (modelo `supabase/email/reset-password.html`).
  /// Não diz se o email tem conta.
  Future<void> sendPasswordCode(String email) => _guard(() async {
    await _db.auth.resetPasswordForEmail(email.trim());
  });

  /// Com o código do email, põe a senha nova. Não entra na conta: depois é só entrar com a senha nova.
  Future<void> resetPassword(String email, String code, String fresh) =>
      _guard(() async {
        final probe = _client();
        try {
          await probe.auth.verifyOTP(
            email: email.trim(),
            token: code.trim(),
            type: OtpType.recovery,
          );
          await probe.auth.updateUser(UserAttributes(password: fresh));
        } finally {
          await _drop(probe);
        }
      });

  /// Entra numa conta (outra pessoa pode já estar em outra conta neste PC).
  Future<OnlineAccount> signIn(String email, String password) =>
      _guard(() async {
        final login = _watch(_client());
        try {
          await login.db.auth.signInWithPassword(
            email: email.trim(),
            password: password,
          );
        } catch (_) {
          await login.watch?.cancel();
          rethrow;
        }
        final old = _logins[login.db.auth.currentUser?.id];
        final a = await _loadProfile(login);
        if (a == null) throw const OnlineError(OnlineProblem.other);
        if (old != null && old != login) {
          await old.watch?.cancel();
          await old.db.dispose();
        }
        _publish();
        unawaited(flush());
        return a;
      });

  /// Sai da conta neste computador. O usuário continua ligado a ela, e as notas que esperavam envio
  /// ficam esperando até alguém entrar de novo.
  Future<void> signOut(String account) async {
    final login = _logins.remove(account);
    try {
      await login?.db.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    await login?.watch?.cancel();
    await local.saveToken(account: account, token: null);
    _publish();
  }

  /// Envia a fila de cada conta com login. Sem rede, para e tenta de novo mais tarde; a nota recusada
  /// sai da fila. Um pedido durante outro envio espera a vez: a fila pode ter crescido.
  Future<void> flush() async {
    while (_sending != null) {
      await _sending;
    }
    final sending = _sending = _flushAll();
    try {
      await sending;
    } finally {
      _sending = null;
    }
  }

  Future<void> _flushAll() async {
    try {
      for (final login in [..._logins.values]) {
        if (login.account case final a?) await _flushOne(login.db, a.id);
      }
    } finally {
      await refreshPending();
    }
  }

  Future<void> _flushOne(SupabaseClient db, String account) async {
    try {
      final queue = await local.pendingUploads(account: account);
      if (queue.isEmpty) return;
      await _sweep(db, account);
      for (final u in queue) {
        _why.remove(u.session);
        try {
          await _submit(db, account, u);
        } on PostgrestException catch (e) {
          final problem = _rpcProblem(e);
          _why[u.session] = problem;
          if (_refusals.contains(e.hint)) {
            await local.uploadRefused(session: u.session, code: e.hint!);
          } else if (problem == OnlineProblem.notBest) {
            await local.uploadCleared(session: u.session);
          } else {
            // Login vencido, limite de envios, sem espaço ou erro do servidor: tenta depois.
            break;
          }
        } on StorageException catch (_) {
          _why[u.session] = OnlineProblem.other;
          break;
        } on AppError catch (_) {
          // A gravação sumiu ou não abre: não há voz para mandar.
          _why[u.session] = OnlineProblem.noVoice;
          await local.uploadCleared(session: u.session);
        }
      }
    } catch (_) {
      // Sem rede: fica para a próxima.
    }
  }

  /// Manda uma sessão: a voz e a curva primeiro, e a nota só com elas lá.
  Future<void> _submit(
    SupabaseClient db,
    String account,
    local.Upload u,
  ) async {
    await db.rpc(
      'session_check',
      params: {'song_hash': u.songHash, 'points': u.points},
    );
    final files = await sharing.shareFiles(session: u.session);
    final voice = _newVoice();
    final paths = _paths(account, voice);
    final store = _files(db);
    try {
      await store.uploadBinary(
        paths[0],
        files.voice,
        fileOptions: const FileOptions(contentType: 'audio/mpeg'),
      );
      await store.uploadBinary(
        paths[1],
        files.curve,
        fileOptions: const FileOptions(contentType: 'application/octet-stream'),
      );
      final rows = await db.rpc(
        'submit_session',
        params: {
          'song_hash': u.songHash,
          'chart': u.chart,
          'summary': jsonDecode(u.summary),
          'voice': voice,
          'artist': u.artist,
          'title': u.title,
          'program': u.program,
          'usdb': files.usdb,
        },
      );
      final r = (rows as List).single as Map<String, dynamic>;
      await local.uploadSent(
        session: u.session,
        remote: (r['score_id'] as num).toInt(),
        replaced: bridge.Int64List.fromList([
          for (final id in r['replaced'] as List) (id as num).toInt(),
        ]),
      );
      await _erase(db, account, [
        for (final v in r['voices'] as List) v as String,
      ]);
    } on PostgrestException {
      // A nota não entrou: a voz não fica lá.
      await _erase(db, account, [voice]);
      rethrow;
    }
  }

  /// A pessoa autorizou mandar esta sessão, a nota com a voz: entra na fila e sobe já, se houver internet.
  /// Devolve o estado depois da tentativa ([UploadStatus.pending] = ficou na fila, sem rede ou sem login);
  /// se o servidor explicou por que não, falha com o motivo.
  Future<UploadStatus> send(int session) async {
    final status = await local.sendSession(session: session);
    if (status != UploadStatus.pending) return status;
    await flush();
    final after = await local.uploadStatus(session: session);
    if (_why.remove(session) case final why?
        when after != UploadStatus.refused) {
      throw OnlineError(why);
    }
    return after;
  }

  /// Das [sessions], as que não entrariam no placar mundial porque a pessoa já tem lá uma nota igual ou maior na
  /// música, com essa nota. Sem internet, a sessão fica de fora: quem decide é o servidor, no envio.
  Future<Map<int, int>> better(Iterable<int> sessions) async {
    try {
      final all = bridge.Int64List.fromList([...sessions]);
      return await betterThan(await local.shareTargets(sessions: all));
    } catch (_) {
      return const {};
    }
  }

  /// [better], para quem já tem os dados das sessões (a que ainda não foi salva tem o número 0).
  Future<Map<int, int>> betterThan(List<local.ShareTarget> targets) async {
    final songs = <String, List<local.ShareTarget>>{};
    for (final t in targets) {
      songs.putIfAbsent(t.songHash, () => []).add(t);
    }
    final found = <int, int>{};
    Future<void> look(String hash, List<local.ShareTarget> all) async {
      String name(local.ShareTarget t) =>
          (_logins[t.account]?.account?.username ?? t.username).toLowerCase();
      try {
        final ranks = await places(hash, {...all.map(name)}.toList());
        for (final OnlineRank(:entry) in ranks) {
          // Nota de antes da 0.20, sem a voz: não impede o envio.
          if (!entry.shared) continue;
          for (final t in all) {
            if (name(t) == entry.username.toLowerCase() &&
                entry.points >= t.points) {
              found[t.session] = entry.points;
            }
          }
        }
      } catch (_) {
        // Sem rede: o botão fica normal.
      }
    }

    // Poucos pedidos de cada vez.
    final left = songs.entries.iterator;
    Future<void> work() async {
      while (left.moveNext()) {
        final MapEntry(:key, :value) = left.current;
        await look(key, value);
      }
    }

    await Future.wait([for (var i = 0; i < 6; i++) work()]);
    return found;
  }

  // ---------------------------------------------------------------- ouvir as sessões

  static StorageFileApi _files(SupabaseClient db) => db.storage.from('sessoes');

  /// Voz e curva de uma sessão, no servidor.
  static List<String> _paths(String owner, String voice) => [
    '$owner/$voice.mp3',
    '$owner/$voice.curva',
  ];

  /// Um código sorteado para os arquivos de uma sessão.
  static String _newVoice() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  /// A conta com login neste PC que tem este nome de usuário, se há.
  OnlineAccount? accountNamed(String username) => accounts.value
      .where((a) => a.username.toLowerCase() == username.toLowerCase())
      .firstOrNull;

  /// Retira do placar mundial a sessão de uma nota da conta [account], inteira: a nota, a voz e a curva. No PC em
  /// que foi cantada ela continua, e pode ser enviada de novo.
  Future<void> withdraw(String account, int score) => _guard(() async {
    if (reader case final r?) return r.withdraw(account, score);
    final login = _logins[account];
    if (login?.account == null) {
      throw const OnlineError(OnlineProblem.noLogin);
    }
    final voice = await login!.db.rpc(
      'withdraw_score',
      params: {'score': score},
    );
    await local.scoreWithdrawn(remote: score);
    if (voice is String) await _erase(login.db, account, [voice]);
  });

  /// Apaga vozes que ninguém mais ouve. Se falhar, o próximo envio tenta de novo ([_sweep]).
  Future<void> _erase(
    SupabaseClient db,
    String account,
    List<String> voices,
  ) async {
    if (voices.isEmpty) return;
    try {
      await _files(db).remove([for (final v in voices) ..._paths(account, v)]);
    } catch (_) {}
  }

  /// Sobras de envios interrompidos há mais de uma hora.
  Future<void> _sweep(SupabaseClient db, String account) async {
    final used = {
      for (final v in await db.rpc('my_voices') as List) v as String,
    };
    final old = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    final found = await _files(db)
        .list(path: account, searchOptions: const SearchOptions(limit: 1000));
    final left = [
      for (final f in found)
        if (!used.contains(f.name.split('.').first) &&
            (DateTime.tryParse(f.createdAt ?? '')?.isBefore(old) ?? false))
          '$account/${f.name}',
    ];
    if (left.isNotEmpty) await _files(db).remove(left);
  }

  /// Baixa a sessão de uma nota do placar (ou usa a cópia que já está aqui, se ainda é permitida).
  Future<Heard> hear(int score) => _guard(() async {
    if (reader case final r?) return r.hear(score);
    final login = _logins.values.where((l) => l.account != null).firstOrNull;
    if (login == null) throw const OnlineError(OnlineProblem.noLogin);
    final rows = await login.db.rpc('shared_session', params: {'score': score});
    final r = (rows as List).firstOrNull as Map<String, dynamic>?;
    if (r == null) {
      await sharing.forgetShared(score: score);
      throw const OnlineError(OnlineProblem.gone);
    }
    if (!await sharing.hasShared(score: score)) {
      final paths = _paths(r['owner'] as String, r['voice'] as String);
      final store = _files(login.db);
      final (voice, curve) = await (
        store.download(paths[0]),
        store.download(paths[1]),
      ).wait;
      await sharing.keepShared(score: score, voice: voice, curve: curve);
    }
    final at = DateTime.parse(r['sung_at'] as String).toLocal();
    return Heard(
      sharing.SharedSession(
        score: score,
        username: r['username'] as String,
        points: (r['points'] as num).toInt(),
        sungAt: at.toIso8601String().substring(0, 19),
        artist: (r['artist'] as String?) ?? '',
        title: (r['title'] as String?) ?? '',
        chart: r['chart'] as String,
      ),
      r['song_hash'] as String,
      (r['usdb_id'] as num?)?.toInt(),
    );
  });

  /// As músicas (hash) de que a conta compartilha o `.txt`; `null` = não dá para compartilhar (sem login, ou o servidor
  /// ainda não tem essa parte).
  Future<Set<String>?> sharedTxts(String account) => _guard(() async {
    if (reader case final r?) return r.sharedTxts(account);
    final login = _logins[account];
    if (login?.account == null) return null;
    final rows = await _orOld(() => login!.db.rpc('my_txts'));
    return rows == null ? null : {for (final h in rows as List) h as String};
  });

  /// Compartilha o `.txt` de uma música criada aqui; `null` tira do ar.
  Future<void> shareTxt(String account, String songHash, String? txt) =>
      _guard(() async {
        if (reader case final r?) return r.shareTxt(account, songHash, txt);
        final login = _logins[account];
        if (login?.account == null) {
          throw const OnlineError(OnlineProblem.noLogin);
        }
        await login!.db.rpc(
          txt == null ? 'unshare_txt' : 'share_txt',
          params: {'song_hash': songHash, 'txt': ?txt},
        );
      });

  /// O `.txt` que quem criou a música compartilhou; `null` = ninguém.
  Future<String?> songTxt(String songHash) => _guard(() async {
    if (reader case final r?) return r.songTxt(songHash);
    final login = _logins.values.where((l) => l.account != null).firstOrNull;
    if (login == null) return null;
    final rows = await _orOld(
      () => login.db.rpc('song_txt', params: {'song_hash': songHash}),
    );
    return ((rows as List?)?.firstOrNull as Map<String, dynamic>?)?['txt']
        as String?;
  });

  /// `null` se o servidor ainda não tem a função pedida.
  static Future<Object?> _orOld(Future<Object?> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202') return null;
      rethrow;
    }
  }

  /// Antes de excluir a conta: as vozes dela saem do servidor (o banco não apaga arquivos).
  Future<void> _deleteSessions(SupabaseClient db, String account) async {
    final store = _files(db);
    while (true) {
      final List<FileObject> found;
      try {
        found = await store.list(path: account);
      } on StorageException catch (e) {
        // Servidor ainda sem as sessões: não há o que apagar.
        if (e.message.toLowerCase().contains('bucket not found')) return;
        rethrow;
      }
      if (found.isEmpty) return;
      final gone = await store.remove([
        for (final f in found) '$account/${f.name}',
      ]);
      if (gone.isEmpty) throw const OnlineError(OnlineProblem.other);
    }
  }

  /// O melhor de cada pessoa numa música, do servidor.
  Future<List<OnlinePlace>> top(String songHash) => _guard(() async {
    if (reader case final r?) return r.top(songHash);
    final rows = await _db.rpc('top', params: {'song_hash': songHash, 'n': 20});
    return [
      for (final r in rows as List) OnlinePlace.of(r as Map<String, dynamic>),
    ];
  });

  /// As músicas com nota no placar online, com o 1º lugar (lista "Geral").
  Future<List<OnlineSong>> board() => _guard(() async {
    if (reader case final r?) return r.board();
    final rows = await _db.rpc('board', params: {'n': 500});
    return [
      for (final r in rows as List)
        OnlineSong(
          r['song_hash'] as String,
          (r['artist'] as String?) ?? '',
          (r['title'] as String?) ?? '',
          (r['singers'] as num).toInt(),
          r['leader'] as String,
          (r['points'] as num).toInt(),
          _country(r['leader_country']),
        ),
    ];
  });

  /// A posição destes nomes numa música (quem não cantou não volta).
  Future<List<OnlineRank>> places(String songHash, List<String> names) =>
      _guard(() async {
        if (names.isEmpty) return const <OnlineRank>[];
        if (reader case final r?) return r.places(songHash, names);
        final rows = await _db.rpc(
          'places',
          params: {'song_hash': songHash, 'names': names},
        );
        return [
          for (final r in rows as List)
            OnlineRank(
              (r['place'] as num).toInt(),
              OnlinePlace.of(r as Map<String, dynamic>),
            ),
        ];
      });

  /// Traduz as falhas do Supabase e da rede em [OnlineProblem].
  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on OnlineError {
      rethrow;
    } on AppError {
      rethrow;
    } on StorageException catch (e) {
      throw OnlineError(OnlineProblem.other, e.message);
    } on AuthException catch (e) {
      throw OnlineError(_authProblem(e), e.message);
    } on PostgrestException catch (e) {
      throw OnlineError(_rpcProblem(e), e.message);
    } catch (e) {
      throw OnlineError(OnlineProblem.offline, '$e');
    }
  }

  static OnlineProblem _rpcProblem(PostgrestException e) => switch (e.hint) {
    'username_taken' => OnlineProblem.usernameTaken,
    'username_invalid' => OnlineProblem.usernameInvalid,
    'login' => OnlineProblem.noLogin,
    'not_best' => OnlineProblem.notBest,
    'full' => OnlineProblem.full,
    'rate' => OnlineProblem.tooMany,
    _ => OnlineProblem.other,
  };

  static OnlineProblem _authProblem(AuthException e) {
    final code = e.code ?? '';
    if (e is AuthRetryableFetchException) return OnlineProblem.offline;
    if (code == 'invalid_credentials') return OnlineProblem.wrongLogin;
    if (code == 'email_not_confirmed') return OnlineProblem.emailNotConfirmed;
    if (code == 'weak_password' || e is AuthWeakPasswordException) {
      return OnlineProblem.weakPassword;
    }
    if (code == 'user_already_exists' || code == 'email_exists') {
      return OnlineProblem.emailTaken;
    }
    if (code == 'email_address_invalid' || code == 'validation_failed') {
      return OnlineProblem.badEmail;
    }
    if (code.contains('rate_limit')) return OnlineProblem.tooMany;
    if (code == 'otp_expired' || code == 'otp_invalid') {
      return OnlineProblem.wrongCode;
    }
    if (code == 'same_password') return OnlineProblem.samePassword;
    // O gatilho do perfil falha se o nome foi pego no meio do caminho.
    if (e.message.contains('Database error')) {
      return OnlineProblem.usernameTaken;
    }
    return OnlineProblem.other;
  }
}
