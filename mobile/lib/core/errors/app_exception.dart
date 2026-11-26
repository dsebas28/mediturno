/// Errores de la aplicación. La UI solo trabaja con estos tipos, nunca con excepciones de Dio.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Mensaje en español apto para mostrar al usuario.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sin conexión, timeout o servidor inalcanzable.
final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No hay conexión con el servidor. Revisa tu internet e intenta de nuevo.',
  ]);
}

/// La sesión no es válida y no pudo renovarse: hay que iniciar sesión otra vez.
final class SessionExpiredException extends AppException {
  const SessionExpiredException([
    super.message = 'Tu sesión expiró. Inicia sesión nuevamente.',
  ]);
}

/// Error de negocio o validación devuelto por la API (formato RFC 7807).
final class ApiException extends AppException {
  const ApiException({
    required this.statusCode,
    required this.code,
    required String message,
    this.fieldErrors = const {},
  }) : super(message);

  final int statusCode;

  /// Código estable del backend, p. ej. `SLOT_UNAVAILABLE`, `VALIDATION_ERROR`.
  final String code;

  /// Errores por campo (solo en `VALIDATION_ERROR`): campo → mensaje.
  final Map<String, String> fieldErrors;

  bool get isConflict => statusCode == 409;
  bool get isValidation => code == 'VALIDATION_ERROR';
}

/// Error inesperado (respuesta no reconocida, bug).
final class UnexpectedException extends AppException {
  const UnexpectedException([
    super.message = 'Ocurrió un error inesperado. Intenta más tarde.',
  ]);
}
