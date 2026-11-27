import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../../notifications/push/push_coordinator.dart';
import '../data/auth_repository_impl.dart';
import '../data/models/auth_models.dart';
import '../domain/auth_repository.dart';
import 'session_controller.dart';

/// Casos de uso de autenticación que conectan el repositorio con la sesión local.
/// Al iniciar la sesión, el router redirige solo al área del rol.
class AuthController {
  AuthController(
    this._repository,
    this._session,
    this._storage, {
    this._beforeLogout,
  });

  final AuthRepository _repository;
  final SessionController _session;
  final TokenStorage _storage;

  /// Tareas que requieren la sesión aún válida (p. ej. dar de baja el dispositivo para push).
  final Future<void> Function()? _beforeLogout;

  Future<void> login(String email, String password) async {
    final tokens = await _repository.login(
      email: email,
      password: password,
      deviceName: _deviceName(),
    );
    await _session.start(tokens);
  }

  Future<void> register(RegisterRequest request) async {
    await _session.start(await _repository.register(request));
  }

  Future<void> requestPasswordReset(String email) =>
      _repository.requestPasswordReset(email);

  Future<void> resetPassword(String code, String newPassword) =>
      _repository.resetPassword(code: code, newPassword: newPassword);

  /// Cierra la sesión local SIEMPRE; la revocación en el servidor es de mejor esfuerzo
  /// (si no hay red, el refresh token vence solo).
  Future<void> logout() async {
    try {
      await _beforeLogout?.call();
    } on Exception {
      // Igual que la revocación: de mejor esfuerzo.
    }
    final tokens = await _storage.read();
    if (tokens != null) {
      try {
        await _repository.logout(tokens.refreshToken);
      } on Exception {
        // Se ignora: el cierre local no debe depender de la red.
      }
    }
    await _session.end();
  }

  static String _deviceName() => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'MediTurno · Android',
    TargetPlatform.iOS => 'MediTurno · iOS',
    _ => 'MediTurno',
  };
}

final authControllerProvider = Provider<AuthController>(
  (ref) => AuthController(
    ref.watch(authRepositoryProvider),
    ref.read(sessionControllerProvider.notifier),
    ref.watch(tokenStorageProvider),
    beforeLogout: () => ref.read(pushCoordinatorProvider).unregister(),
  ),
);
