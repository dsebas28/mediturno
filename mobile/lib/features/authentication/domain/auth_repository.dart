import '../../../core/storage/token_storage.dart';
import '../data/models/auth_models.dart';

/// Operaciones de autenticación contra el backend.
/// Todas las implementaciones lanzan [AppException] (nunca errores de Dio).
abstract interface class AuthRepository {
  Future<AuthTokens> login({
    required String email,
    required String password,
    String? deviceName,
  });

  Future<AuthTokens> register(RegisterRequest request);

  /// Siempre termina bien si el servidor respondió: no revela si el correo existe.
  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String code,
    required String newPassword,
  });

  /// Revoca la sesión en el servidor. Es idempotente.
  Future<void> logout(String refreshToken);
}
