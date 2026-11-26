import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Convierte cualquier error de Dio en un [AppException] tipado.
///
/// Entiende el formato de error del backend (RFC 7807 + `code` + `errors`).
abstract final class ApiErrorMapper {
  static AppException fromDio(DioException error) {
    // Un interceptor puede haber adjuntado ya un AppException (p. ej. sesión expirada).
    final inner = error.error;
    if (inner is AppException) {
      return inner;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badCertificate:
        return const NetworkException(
          'No fue posible establecer una conexión segura con el servidor.',
        );
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const UnexpectedException();
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
    }
  }

  static AppException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final code = data['code'];
      final detail = data['detail'];
      if (code is String) {
        return ApiException(
          statusCode: status,
          code: code,
          message: detail is String && detail.isNotEmpty
              ? detail
              : _fallbackMessage(status),
          fieldErrors: _fieldErrors(data['errors']),
        );
      }
    }

    return ApiException(
      statusCode: status,
      code: status >= 500 ? 'INTERNAL_ERROR' : 'HTTP_$status',
      message: _fallbackMessage(status),
    );
  }

  static Map<String, String> _fieldErrors(Object? raw) {
    if (raw is! List) {
      return const {};
    }
    final result = <String, String>{};
    for (final item in raw) {
      if (item is Map && item['field'] is String && item['message'] is String) {
        // Si un campo trae varios errores, se conserva el primero.
        result.putIfAbsent(
          item['field'] as String,
          () => item['message'] as String,
        );
      }
    }
    return result;
  }

  static String _fallbackMessage(int status) => switch (status) {
    401 => 'Debes iniciar sesión para continuar.',
    403 => 'No tienes permiso para realizar esta acción.',
    404 => 'El recurso solicitado no existe.',
    409 => 'La operación entra en conflicto con datos existentes.',
    >= 500 => 'El servidor no está disponible. Intenta más tarde.',
    _ => 'No fue posible completar la solicitud.',
  };
}
