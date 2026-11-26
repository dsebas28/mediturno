import '../../features/authentication/domain/session.dart';

/// Rutas de la app. Cada rol tiene su propia área (`/patient`, `/doctor`, `/admin`).
abstract final class AppRoutes {
  // Públicas
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Paciente
  static const String patientHome = '/patient';
  static const String patientAppointments = '/patient/appointments';
  static const String patientNotifications = '/patient/notifications';
  static const String patientProfile = '/patient/profile';

  // Médico
  static const String doctorHome = '/doctor';
  static const String doctorAgenda = '/doctor/agenda';
  static const String doctorPatients = '/doctor/patients';
  static const String doctorProfile = '/doctor/profile';

  // Administrador
  static const String adminHome = '/admin';
  static const String adminUsers = '/admin/users';
  static const String adminAppointments = '/admin/appointments';
  static const String adminProfile = '/admin/profile';

  /// Rutas accesibles sin sesión (además del splash).
  static const Set<String> public = {
    onboarding,
    login,
    register,
    forgotPassword,
  };

  static String homeFor(UserRole role) => switch (role) {
    UserRole.patient => patientHome,
    UserRole.doctor => doctorHome,
    UserRole.admin => adminHome,
  };

  static String areaFor(UserRole role) => homeFor(role);
}

/// Decide a dónde redirigir según la sesión. Función pura: se prueba sin widgets.
///
/// Devuelve `null` si la ubicación actual es válida.
String? resolveRedirect({
  required SessionState session,
  required bool onboardingSeen,
  required String location,
}) {
  switch (session) {
    case SessionUnknown():
      return location == AppRoutes.splash ? null : AppRoutes.splash;

    case SessionUnauthenticated():
      if (!onboardingSeen) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }
      return AppRoutes.public.contains(location) ? null : AppRoutes.login;

    case SessionAuthenticated(:final user):
      final home = AppRoutes.homeFor(user.primaryRole);
      if (location == AppRoutes.splash || AppRoutes.public.contains(location)) {
        return home;
      }
      // Solo puede navegar dentro del área de su rol principal.
      final area = AppRoutes.areaFor(user.primaryRole);
      final inOwnArea = location == area || location.startsWith('$area/');
      return inOwnArea ? null : home;
  }
}
