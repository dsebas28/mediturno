/// Constantes transversales de la aplicación.
abstract final class AppConstants {
  static const String appName = 'MediTurno';

  /// Locale de presentación (fechas, números).
  static const String locale = 'es_CO';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}

/// Claves de almacenamiento. Las de [secure] solo se usan con almacenamiento cifrado.
abstract final class StorageKeys {
  static const String accessToken = 'auth.access_token';
  static const String refreshToken = 'auth.refresh_token';

  /// Preferencia no sensible (SharedPreferences).
  static const String onboardingSeen = 'app.onboarding_seen';
}

/// Rutas de la API usadas por la capa de red (relativas a `API_BASE_URL`).
abstract final class ApiPaths {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  /// Endpoints que no deben llevar access token ni disparar un refresh ante un 401.
  static const Set<String> unauthenticated = {
    login,
    register,
    refresh,
    logout,
    forgotPassword,
    resetPassword,
  };
}
