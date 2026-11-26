import 'dart:convert';

import 'package:mediturno/core/storage/token_storage.dart';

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
