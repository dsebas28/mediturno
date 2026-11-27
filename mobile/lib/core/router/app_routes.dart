import '../../features/authentication/domain/session.dart';

/// Rutas de la app. Cada rol tiene su propia área (`/patient`, `/doctor`, `/admin`).
abstract final class AppRoutes {
  // Públicas
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String privacyPolicy = '/privacy';

  // Paciente
  static const String patientHome = '/patient';
  static const String patientAppointments = '/patient/appointments';
  static const String patientNotifications = '/patient/notifications';
  static const String patientNotificationSettings =
      '/patient/notifications/settings';
  static const String patientProfile = '/patient/profile';
  static const String patientProfileEdit = '/patient/profile/edit';
  static const String patientSessions = '/patient/profile/sessions';
  static const String patientSpecialties = '/patient/specialties';
  static const String patientDoctors = '/patient/doctors';

  static String patientDoctorDetail(int id) => '$patientDoctors/$id';
  static String patientBook(int doctorId) => '$patientDoctors/$doctorId/book';
  static String patientBookConfirm(int doctorId) =>
      '${patientBook(doctorId)}/confirm';
  static String patientAppointmentDetail(int id) => '$patientAppointments/$id';
  static String patientReschedule(int id) =>
      '${patientAppointmentDetail(id)}/reschedule';
  static String patientRescheduleConfirm(int id) =>
      '${patientReschedule(id)}/confirm';
  static String patientMedicalRecord(int id) =>
      '${patientAppointmentDetail(id)}/record';

  static String patientDoctorsBySpecialty(int specialtyId, String name) => Uri(
    path: patientDoctors,
    queryParameters: {'specialtyId': '$specialtyId', 'name': name},
  ).toString();

  // Médico
  static const String doctorHome = '/doctor';
  static const String doctorAgenda = '/doctor/agenda';
  static const String doctorPatients = '/doctor/patients';
  static const String doctorProfile = '/doctor/profile';
  static const String doctorProfileEdit = '/doctor/profile/edit';
  static const String doctorSessions = '/doctor/profile/sessions';
  static const String doctorSchedules = '/doctor/schedules';
  static const String doctorAvailability = '/doctor/schedules/availability';
  static const String doctorNotifications = '/doctor/notifications';
  static const String doctorNotificationSettings =
      '/doctor/notifications/settings';

  static String doctorAppointmentDetail(int id) => '$doctorAgenda/$id';
  static String doctorCompleteAppointment(int id) =>
      '${doctorAppointmentDetail(id)}/complete';
  static String doctorMedicalRecord(int id) =>
      '${doctorAppointmentDetail(id)}/record';

  // Administrador
  static const String adminHome = '/admin';
  static const String adminUsers = '/admin/users';
  static const String adminAppointments = '/admin/appointments';
  static const String adminProfile = '/admin/profile';
  static const String adminSessions = '/admin/profile/sessions';
  static const String adminNotificationSettings =
      '/admin/profile/notifications';
  static const String adminDoctors = '/admin/doctors';
  static const String adminDoctorNew = '/admin/doctors/new';
  static const String adminPatients = '/admin/patients';
  static const String adminPatientNew = '/admin/patients/new';
  static const String adminSpecialties = '/admin/specialties';
  static const String adminBroadcast = '/admin/broadcast';

  static String adminDoctorEdit(int id) => '$adminDoctors/$id';
  static String adminPatientEdit(int id) => '$adminPatients/$id';
  static String adminAppointmentDetail(int id) => '$adminAppointments/$id';

  /// Rutas accesibles sin sesión (además del splash).
  static const Set<String> public = {
    onboarding,
    login,
    register,
    forgotPassword,
    privacyPolicy,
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
