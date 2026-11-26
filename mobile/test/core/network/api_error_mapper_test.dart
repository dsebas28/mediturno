import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/core/network/api_error_mapper.dart';

DioException _badResponse(int status, Object? data) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  test('traduce un ProblemDetail del backend', () {
    final error = ApiErrorMapper.fromDio(
      _badResponse(409, {
        'status': 409,
        'code': 'SLOT_UNAVAILABLE',
        'detail': 'El horario seleccionado ya no está disponible.',
      }),
    );

    expect(error, isA<ApiException>());
    final api = error as ApiException;
    expect(api.code, 'SLOT_UNAVAILABLE');
    expect(api.isConflict, isTrue);
    expect(api.message, 'El horario seleccionado ya no está disponible.');
  });

  test('extrae errores de validación por campo', () {
    final api = ApiErrorMapper.fromDio(
      _badResponse(400, {
        'code': 'VALIDATION_ERROR',
        'detail': 'Los datos enviados no son válidos.',
        'errors': [
          {'field': 'email', 'message': 'El correo no es válido'},
          {'field': 'email', 'message': 'segundo error ignorado'},
          {'field': 'password', 'message': 'Mínimo 8 caracteres'},
        ],
      }),
    ) as ApiException;

    expect(api.isValidation, isTrue);
    expect(api.fieldErrors, {
      'email': 'El correo no es válido',
      'password': 'Mínimo 8 caracteres',
    });
  });

  test('usa un mensaje genérico si la respuesta no es del backend', () {
    final api = ApiErrorMapper.fromDio(
      _badResponse(502, '<html>Bad gateway</html>'),
    ) as ApiException;

    expect(api.code, 'INTERNAL_ERROR');
    expect(api.message, isNot(contains('html')));
  });

  test('timeouts y errores de conexión son NetworkException', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    ]) {
      final error = ApiErrorMapper.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: type,
        ),
      );
      expect(error, isA<NetworkException>(), reason: '$type');
    }
  });

  test('respeta un AppException adjuntado por un interceptor', () {
    final error = ApiErrorMapper.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        error: const SessionExpiredException(),
      ),
    );
    expect(error, isA<SessionExpiredException>());
  });
}
