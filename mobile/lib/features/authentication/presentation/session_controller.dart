import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../domain/session.dart';

/// Fuente de verdad de la sesión en la app.
///
/// - [restore] se llama desde el splash al arrancar.
/// - [start] lo usará el login (Fase 6).
/// - [updateTokens] lo usa el interceptor de red tras renovar tokens.
/// - [end] cierra la sesión localmente (logout o refresh fallido).
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionUnknown();

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  Future<void> restore() async {
    final tokens = await _storage.read();
    if (tokens == null) {
      state = const SessionUnauthenticated();
      return;
    }
    // Un access token expirado no cierra la sesión: el interceptor lo renovará
    // con el refresh token en la primera petición.
    final user = SessionUser.fromAccessToken(tokens.accessToken);
    if (user == null) {
      await _storage.clear();
      state = const SessionUnauthenticated();
      return;
    }
    state = SessionAuthenticated(user);
  }

  Future<void> start(AuthTokens tokens) => updateTokens(tokens);

  Future<void> updateTokens(AuthTokens tokens) async {
    final user = SessionUser.fromAccessToken(tokens.accessToken);
    if (user == null) {
      await end();
      return;
    }
    await _storage.save(tokens);
    state = SessionAuthenticated(user);
  }

  Future<void> end() async {
    await _storage.clear();
    state = const SessionUnauthenticated();
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);
