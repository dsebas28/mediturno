import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import 'api_error_mapper.dart';

/// Ejecuta una llamada HTTP y convierte cualquier fallo en [AppException].
/// Así los repositorios nunca filtran errores de Dio ni de parseo a la interfaz.
Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw ApiErrorMapper.fromDio(e);
  } on AppException {
    rethrow;
  } on TypeError {
    // Respuesta con forma inesperada (contrato roto).
    throw const UnexpectedException();
  } on FormatException {
    throw const UnexpectedException();
  }
}

/// Mensaje apto para el usuario a partir de cualquier error.
String errorMessage(Object error) => error is AppException
    ? error.message
    : 'Ocurrió un error inesperado. Intenta más tarde.';
