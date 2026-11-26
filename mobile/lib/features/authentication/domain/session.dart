import '../../../core/utils/jwt_decoder.dart';

/// Roles del sistema. [claim] coincide con el nombre del rol en el backend.
enum UserRole {
  patient('ROLE_PATIENT'),
  doctor('ROLE_DOCTOR'),
  admin('ROLE_ADMIN');

  const UserRole(this.claim);

  final String claim;

  static UserRole? fromClaim(String value) {
    for (final role in values) {
      if (role.claim == value) {
        return role;
      }
    }
    return null;
  }
}

/// Usuario de la sesión, derivado de los claims del access token.
class SessionUser {
  const SessionUser({
    required this.id,
    required this.email,
    required this.roles,
  });

  final int id;
  final String email;
  final Set<UserRole> roles;

  /// Rol que define la experiencia principal (menú y rutas): admin > médico > paciente.
  UserRole get primaryRole {
    if (roles.contains(UserRole.admin)) return UserRole.admin;
    if (roles.contains(UserRole.doctor)) return UserRole.doctor;
    return UserRole.patient;
  }

  /// Construye el usuario a partir del JWT (`sub`, `email`, `roles`).
  /// Devuelve `null` si faltan claims o no hay ningún rol reconocido.
  static SessionUser? fromAccessToken(String token) {
    final claims = JwtDecoder.claims(token);
    if (claims == null) {
      return null;
    }
    final id = int.tryParse('${claims['sub']}');
    final email = claims['email'];
    final rawRoles = claims['roles'];
    if (id == null || email is! String || rawRoles is! List) {
      return null;
    }
    final roles = rawRoles
        .whereType<String>()
        .map(UserRole.fromClaim)
        .whereType<UserRole>()
        .toSet();
    if (roles.isEmpty) {
      return null;
    }
    return SessionUser(id: id, email: email, roles: roles);
  }
}

/// Estado de la sesión que gobierna la navegación.
sealed class SessionState {
  const SessionState();
}

/// Aún no se ha leído el almacenamiento (se muestra el splash).
final class SessionUnknown extends SessionState {
  const SessionUnknown();
}

final class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}

final class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);

  final SessionUser user;
}
