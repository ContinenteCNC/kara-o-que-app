import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

import 'src/rust/api/online.dart' as local;
import 'src/rust/api/online.dart' show UploadStatus;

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
  const OnlineAccount(this.id, this.username, this.email);

  final String id;
  final String username;
  final String email;
}

class OnlinePlace {
  const OnlinePlace(this.username, this.points, this.tone, this.sungAt);

  final String username;
  final int points;
  final int tone;
  final DateTime sungAt;
}

/// Uma música no placar online, na lista "Geral".
class OnlineSong {
  const OnlineSong(
    this.hash,
    this.artist,
    this.title,
    this.singers,
    this.leader,
    this.points,
  );

  final String hash;
  final String artist;
  final String title;
  final int singers;

  /// 1º lugar: nome e nota.
  final String leader;
  final int points;
}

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
}

/// Nome de usuário: 3 a 20 letras sem acento, números, `_`, `.` ou `-` (a mesma regra do banco).
final usernamePattern = RegExp(r'^[A-Za-z0-9_.-]{3,20}$');

/// Códigos de recusa da função `submit_score` (o `hint` do erro): a nota não vai mais.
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

/// A conta do ranking online e a fila de envio. A conta é opcional: sem ela tudo funciona offline.
class Online {
  Online._();

  static final instance = Online._();

  SupabaseClient? _client;

  /// Quem entrou; `null` = sem conta.
  final account = ValueNotifier<OnlineAccount?>(null);

  /// Notas esperando envio na conta atual.
  final pending = ValueNotifier<int>(0);

  bool _flushing = false;
  Timer? _timer;

  bool get available => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  /// Nos testes: o placar sem servidor.
  @visibleForTesting
  OnlineReader? reader;

  SupabaseClient get _db => _client ??= SupabaseClient(
    supabaseUrl,
    supabaseKey,
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
  );

  /// Ao abrir o programa: volta ao login guardado e envia o que estiver na fila.
  Future<void> start() async {
    if (!available) return;
    _db.auth.onAuthStateChange.listen((e) {
      final s = e.session;
      if (e.event == AuthChangeEvent.signedOut) {
        unawaited(local.saveLogin(session: null));
      } else if (s != null) {
        unawaited(local.saveLogin(session: jsonEncode(s.toJson())));
      }
    }, onError: (_) {});
    final saved = await local.savedLogin();
    if (saved != null) {
      try {
        await _db.auth.recoverSession(saved);
        await _loadProfile();
      } on AuthException catch (_) {
        // Login vencido ou revogado: fica sem conta até entrar de novo. Sem rede, tenta depois.
      } catch (_) {}
    }
    _timer ??= Timer.periodic(const Duration(minutes: 5), (_) => flush());
    unawaited(flush());
  }

  Future<void> _loadProfile() async {
    final user = _db.auth.currentUser;
    if (user == null) {
      account.value = null;
      return;
    }
    final row = await _db
        .from('profiles')
        .select('username')
        .eq('id', user.id)
        .maybeSingle();
    final name =
        row?['username'] as String? ??
        user.userMetadata?['username'] as String? ??
        '';
    account.value = OnlineAccount(user.id, name, user.email ?? '');
    await refreshPending();
  }

  Future<void> refreshPending() async {
    final a = account.value;
    pending.value = a == null ? 0 : await local.pendingCount(account: a.id);
  }

  /// O nome está livre? Confere no servidor.
  Future<bool> usernameAvailable(String name) => _guard(() async {
    final free = await _db.rpc('username_available', params: {'name': name});
    return free == true;
  });

  /// Cria a conta. Devolve `true` se já entrou; `false` = falta confirmar o email.
  /// [language] (das telas) escolhe o idioma do email de confirmação.
  Future<bool> signUp(
    String email,
    String password,
    String username, {
    String language = 'pt',
  }) => _guard(() async {
    if (!usernamePattern.hasMatch(username)) {
      throw const OnlineError(OnlineProblem.usernameInvalid);
    }
    if (!await usernameAvailable(username)) {
      throw const OnlineError(OnlineProblem.usernameTaken);
    }
    final r = await _db.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: confirmedPage,
      // `lang` escolhe o idioma do email de confirmação (supabase/email/confirm-signup.html).
      data: {'username': username, 'lang': language},
    );
    if (r.session == null) return false;
    await _loadProfile();
    return true;
  });

  Future<void> signIn(String email, String password) => _guard(() async {
    await _db.auth.signInWithPassword(email: email.trim(), password: password);
    await _loadProfile();
    unawaited(flush());
  });

  /// Sai da conta neste computador. As notas que esperavam envio ficam esperando.
  Future<void> signOut() async {
    try {
      await _db.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    await local.saveLogin(session: null);
    account.value = null;
    pending.value = 0;
  }

  /// Envia a fila. Sem rede, para e tenta de novo mais tarde; a nota recusada sai da fila.
  Future<void> flush() async {
    final a = account.value;
    if (a == null || _flushing) return;
    _flushing = true;
    try {
      for (final u in await local.pendingUploads(account: a.id)) {
        try {
          final id = await _db.rpc(
            'submit_score',
            params: {
              'song_hash': u.songHash,
              'chart': u.chart,
              'summary': jsonDecode(u.summary),
              'artist': u.artist,
              'title': u.title,
              'program': u.program,
            },
          );
          await local.uploadSent(
            session: u.session,
            remote: (id as num).toInt(),
          );
        } on PostgrestException catch (e) {
          if (_refusals.contains(e.hint)) {
            await local.uploadRefused(session: u.session, code: e.hint!);
          } else {
            // Login vencido, limite de envios ou erro do servidor: tenta depois.
            break;
          }
        }
      }
    } catch (_) {
      // Sem rede: fica para a próxima.
    } finally {
      _flushing = false;
      await refreshPending();
    }
  }

  /// A pessoa escolheu mandar esta sessão: entra na fila e sobe já, se houver internet. Devolve o estado
  /// depois da tentativa ([UploadStatus.pending] = ficou na fila, sem rede ou com limite de envios).
  Future<UploadStatus> send(int session) async {
    final status = await local.sendSession(session: session);
    if (status != UploadStatus.pending) return status;
    await flush();
    return local.uploadStatus(session: session);
  }

  /// O melhor de cada pessoa numa música, do servidor.
  Future<List<OnlinePlace>> top(String songHash) => _guard(() async {
    if (reader case final r?) return r.top(songHash);
    final rows = await _db.rpc('top', params: {'song_hash': songHash, 'n': 20});
    return [
      for (final r in rows as List)
        OnlinePlace(
          r['username'] as String,
          (r['points'] as num).toInt(),
          (r['tone'] as num).toInt(),
          DateTime.parse(r['sung_at'] as String).toLocal(),
        ),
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
              OnlinePlace(
                r['username'] as String,
                (r['points'] as num).toInt(),
                (r['tone'] as num).toInt(),
                DateTime.parse(r['sung_at'] as String).toLocal(),
              ),
            ),
        ];
      });

  /// Traduz as falhas do Supabase e da rede em [OnlineProblem].
  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on OnlineError {
      rethrow;
    } on AuthException catch (e) {
      throw OnlineError(_authProblem(e), e.message);
    } on PostgrestException catch (e) {
      throw OnlineError(OnlineProblem.other, e.message);
    } catch (e) {
      throw OnlineError(OnlineProblem.offline, '$e');
    }
  }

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
    // O gatilho do perfil falha se o nome foi pego no meio do caminho.
    if (e.message.contains('Database error')) {
      return OnlineProblem.usernameTaken;
    }
    return OnlineProblem.other;
  }
}
