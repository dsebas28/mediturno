import 'dart:convert';

/// Lectura del payload de un JWT **sin verificar la firma**.
///
/// Solo se usa para decisiones de interfaz (qué menú mostrar, si el token ya expiró).
/// La autorización real siempre la hace el backend validando la firma.
abstract final class JwtDecoder {
  /// Devuelve los claims o `null` si el token no tiene formato JWT válido.
  static Map<String, dynamic>? claims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return null;
    }
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// Fecha de expiración (`exp`, segundos epoch) o `null` si no existe.
  static DateTime? expiration(String token) {
    final exp = claims(token)?['exp'];
    return exp is int
        ? DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true)
        : null;
  }

  /// `true` si el token expira antes de `now + leeway`.
  static bool isExpired(
    String token, {
    Duration leeway = const Duration(seconds: 30),
    DateTime? now,
  }) {
    final exp = expiration(token);
    if (exp == null) {
      return true;
    }
    return !(now ?? DateTime.now().toUtc()).add(leeway).isBefore(exp);
  }
}
