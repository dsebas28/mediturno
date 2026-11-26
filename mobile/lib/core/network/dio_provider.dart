import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/presentation/session_controller.dart';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: AppConfig.apiBaseUrl,
  connectTimeout: AppConstants.connectTimeout,
  receiveTimeout: AppConstants.receiveTimeout,
  sendTimeout: AppConstants.sendTimeout,
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
  headers: {'Accept': 'application/json'},
);

/// Dio sin autenticación: endpoints públicos, refresh de tokens y reintentos.
final plainDioProvider = Provider<Dio>((ref) => Dio(_baseOptions()));

/// Contrato del backend: `POST /auth/refresh {refreshToken}` → `{accessToken, refreshToken}`.
Future<AuthTokens> refreshTokens(Dio client, String refreshToken) async {
  final response = await client.post<Map<String, dynamic>>(
    ApiPaths.refresh,
    data: {'refreshToken': refreshToken},
  );
  final data = response.data;
  final access = data?['accessToken'];
  final refresh = data?['refreshToken'];
  if (access is! String || refresh is! String) {
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
      message: 'Respuesta de refresh inválida',
    );
  }
  return AuthTokens(accessToken: access, refreshToken: refresh);
}

/// Dio principal de la app: adjunta el access token y renueva la sesión ante un 401.
final dioProvider = Provider<Dio>((ref) {
  final plain = ref.watch(plainDioProvider);
  final session = ref.read(sessionControllerProvider.notifier);

  final dio = Dio(_baseOptions())
    ..interceptors.add(
      AuthInterceptor(
        storage: ref.watch(tokenStorageProvider),
        refresh: (token) => refreshTokens(plain, token),
        retryClient: plain,
        onTokensRefreshed: session.updateTokens,
        onSessionExpired: session.end,
      ),
    );

  if (kDebugMode) {
    // Solo método, URL y estado: nunca cuerpos ni cabeceras (contienen datos personales y tokens).
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
        logPrint: (line) => debugPrint('[api] $line'),
      ),
    );
  }
  return dio;
});
