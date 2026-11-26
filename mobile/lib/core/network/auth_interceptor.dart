import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';

/// Renueva los tokens usando el refresh token. Lanza [DioException] si falla.
typedef TokenRefresher = Future<AuthTokens> Function(String refreshToken);

/// Adjunta el access token y renueva la sesión ante un 401.
///
/// Al ser un [QueuedInterceptor], los errores se procesan de uno en uno: si varias
/// peticiones reciben 401 a la vez, solo la primera llama a `/auth/refresh`; las demás
/// detectan que el token ya cambió y se reintentan con el nuevo (refresh único).
///
/// Los reintentos usan [retryClient], un Dio SIN este interceptor, para no volver a
/// encolarse detrás del error que se está procesando (evita un bloqueo mutuo).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._storage,
    required this._refresh,
    required this._retryClient,
    required this._onTokensRefreshed,
    required this._onSessionExpired,
  });

  static const String _retriedKey = 'auth.retried';

  final TokenStorage _storage;
  final TokenRefresher _refresh;
  final Dio _retryClient;
  final Future<void> Function(AuthTokens tokens) _onTokensRefreshed;
  final Future<void> Function() _onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublic(options)) {
      final tokens = await _storage.read();
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final shouldRefresh =
        err.response?.statusCode == 401 &&
        !_isPublic(options) &&
        options.extra[_retriedKey] != true;
    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    final current = await _storage.read();
    if (current == null) {
      await _onSessionExpired();
      handler.next(_sessionExpired(err));
      return;
    }

    var tokens = current;
    // Si el token enviado sigue siendo el guardado, nadie lo ha renovado aún.
    if (_sentToken(options) == current.accessToken) {
      try {
        tokens = await _refresh(current.refreshToken);
        await _onTokensRefreshed(tokens);
      } on DioException catch (refreshError) {
        if (_isRejection(refreshError)) {
          // Refresh inválido, expirado o revocado: la sesión terminó.
          await _onSessionExpired();
          handler.next(_sessionExpired(err));
        } else {
          // Fallo de red o del servidor: NO se cierra la sesión; se informa el error.
          handler.next(refreshError);
        }
        return;
      }
    }

    options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await _retryClient.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool _isPublic(RequestOptions options) =>
      ApiPaths.unauthenticated.contains(options.path);

  static String? _sentToken(RequestOptions options) {
    final header = options.headers['Authorization'];
    return header is String && header.startsWith('Bearer ')
        ? header.substring('Bearer '.length)
        : null;
  }

  /// El servidor respondió y rechazó el refresh (4xx).
  static bool _isRejection(DioException error) {
    final status = error.response?.statusCode;
    return status != null && status >= 400 && status < 500;
  }

  static DioException _sessionExpired(DioException original) =>
      original.copyWith(
        error: const SessionExpiredException(),
        message: 'Sesión expirada',
      );
}
