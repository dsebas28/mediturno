import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/core/network/api_error_mapper.dart';
import 'package:mediturno/core/network/auth_interceptor.dart';
import 'package:mediturno/core/storage/token_storage.dart';

import '../../support/fakes.dart';

/// Servidor falso: `/data` responde 200 solo con el token [validToken]; si no, 401.
class _FakeServer implements HttpClientAdapter {
  _FakeServer(this.validToken);

  String validToken;
  final List<String?> receivedAuth = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final auth = options.headers['Authorization'] as String?;
    receivedAuth.add(auth);
    final ok = auth == 'Bearer $validToken';
    return ResponseBody.fromString(
      jsonEncode(ok ? {'ok': true} : {'code': 'INVALID_TOKEN'}),
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

DioException _refreshRejected() {
  final options = RequestOptions(path: '/auth/refresh');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: 401),
  );
}

void main() {
  late _FakeServer server;
  late InMemoryTokenStorage storage;
  late Dio dio;
  late int refreshCalls;
  late int sessionExpiredCalls;
  late Future<AuthTokens> Function(String) refreshBehavior;

  setUp(() {
    server = _FakeServer('a2');
    storage = InMemoryTokenStorage(
      const AuthTokens(accessToken: 'a1', refreshToken: 'r1'),
    );
    refreshCalls = 0;
    sessionExpiredCalls = 0;
    refreshBehavior = (refreshToken) async {
      // Latencia para que las peticiones concurrentes coincidan durante el refresh.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const AuthTokens(accessToken: 'a2', refreshToken: 'r2');
    };

    final retryClient = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = server;
    dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = server
      ..interceptors.add(
        AuthInterceptor(
          storage: storage,
          refresh: (token) {
            refreshCalls++;
            return refreshBehavior(token);
          },
          retryClient: retryClient,
          onTokensRefreshed: storage.save,
          onSessionExpired: () async {
            sessionExpiredCalls++;
            await storage.clear();
          },
        ),
      );
  });

  test('adjunta el access token a las peticiones protegidas', () async {
    server.validToken = 'a1';

    final response = await dio.get<dynamic>('/data');

    expect(response.statusCode, 200);
    expect(server.receivedAuth.single, 'Bearer a1');
  });

  test('no adjunta token a los endpoints públicos de autenticación', () async {
    await dio
        .post<dynamic>('/auth/login')
        .catchError(
          (Object _) => Response<dynamic>(requestOptions: RequestOptions()),
        );

    expect(server.receivedAuth.single, isNull);
    expect(refreshCalls, 0);
  });

  test('ante un 401 renueva los tokens y reintenta la petición', () async {
    final response = await dio.get<dynamic>('/data');

    expect(response.statusCode, 200);
    expect(refreshCalls, 1);
    expect(storage.tokens!.accessToken, 'a2');
    expect(server.receivedAuth, ['Bearer a1', 'Bearer a2']);
  });

  test(
    'varias peticiones simultáneas con 401 provocan UN solo refresh',
    () async {
      final responses = await Future.wait([
        dio.get<dynamic>('/data'),
        dio.get<dynamic>('/data'),
        dio.get<dynamic>('/data'),
      ]);

      expect(responses.map((r) => r.statusCode), everyElement(200));
      expect(refreshCalls, 1);
    },
  );

  test('si el refresh es rechazado, cierra la sesión', () async {
    refreshBehavior = (_) async => throw _refreshRejected();

    final error = await dio
        .get<dynamic>('/data')
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    expect(ApiErrorMapper.fromDio(error!), isA<SessionExpiredException>());
    expect(sessionExpiredCalls, 1);
    expect(storage.tokens, isNull);
  });

  test('si el refresh falla por red, NO cierra la sesión', () async {
    refreshBehavior = (_) async => throw DioException(
      requestOptions: RequestOptions(path: '/auth/refresh'),
      type: DioExceptionType.connectionError,
    );

    final error = await dio
        .get<dynamic>('/data')
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    expect(ApiErrorMapper.fromDio(error!), isA<NetworkException>());
    expect(sessionExpiredCalls, 0);
    expect(storage.tokens, isNotNull);
  });

  test('no entra en bucle si el reintento vuelve a dar 401', () async {
    server.validToken = 'ninguno';

    final error = await dio
        .get<dynamic>('/data')
        .then<DioException?>(
          (_) => null,
          onError: (Object e) => e as DioException,
        );

    expect(error!.response?.statusCode, 401);
    expect(refreshCalls, 1);
    expect(server.receivedAuth, hasLength(2));
  });
}
