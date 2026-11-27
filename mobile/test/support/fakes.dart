import 'dart:convert';

import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/features/authentication/data/models/auth_models.dart';
import 'package:mediturno/features/authentication/domain/auth_repository.dart';

/// Repositorio de autenticación falso: registra las llamadas y permite simular errores.
class FakeAuthRepository implements AuthRepository {
  /// Si no es null, la siguiente operación lanza este error.
  AppException? nextError;

  /// Roles del token que se emite al iniciar sesión o registrarse.
  List<String> roles = const ['ROLE_PATIENT'];

  final List<String> calls = [];
  RegisterRequest? lastRegister;
  String? lastResetCode;
  String? loggedOutToken;

  void _maybeThrow() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  AuthTokens _tokens() => AuthTokens(
    accessToken: buildJwt(roles: roles),
    refreshToken: 'refresh-1',
  );

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    calls.add('login:$email');
    _maybeThrow();
    return _tokens();
  }

  @override
  Future<AuthTokens> register(RegisterRequest request) async {
    calls.add('register:${request.email}');
    lastRegister = request;
    _maybeThrow();
    return _tokens();
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    calls.add('forgot:$email');
    _maybeThrow();
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    calls.add('reset');
    lastResetCode = code;
    _maybeThrow();
  }

  @override
  Future<void> logout(String refreshToken) async {
    calls.add('logout');
    loggedOutToken = refreshToken;
  }
}

/// Construye un JWT de prueba (firma falsa: la app nunca verifica firmas).
String buildJwt({
  int sub = 1,
  String email = 'paciente@test.dev',
  List<String> roles = const ['ROLE_PATIENT'],
  DateTime? expiresAt,
  Map<String, Object?>? overrideClaims,
}) {
  String encode(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

  final exp =
      (expiresAt ?? DateTime.now().add(const Duration(minutes: 15)))
          .millisecondsSinceEpoch ~/
      1000;
  final claims =
      overrideClaims ??
      {'sub': '$sub', 'email': email, 'roles': roles, 'exp': exp};
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode(claims)}.firma';
}

/// Almacenamiento de tokens en memoria para pruebas.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this.tokens]);

  AuthTokens? tokens;
  int clearCalls = 0;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> save(AuthTokens tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async {
    clearCalls++;
    tokens = null;
  }
}
