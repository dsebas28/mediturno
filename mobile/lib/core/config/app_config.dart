/// Configuración por ambiente inyectada en compilación con `--dart-define`.
///
/// Ejemplo:
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1 --dart-define=APP_ENV=dev
/// ```
/// `10.0.2.2` es la IP con la que el emulador de Android llega al `localhost` del PC.
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static bool get isProduction => environment == 'prod';

  /// Activa el push con Firebase. Requiere `google-services.json` (Android) y
  /// `GoogleService-Info.plist` (iOS). Sin Firebase, la app usa solo el centro de notificaciones.
  static const bool firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');
}
