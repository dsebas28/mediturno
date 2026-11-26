import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/router/app_routes.dart';
import 'package:mediturno/features/authentication/domain/session.dart';

SessionAuthenticated _as(UserRole role) =>
    SessionAuthenticated(SessionUser(id: 1, email: 'x@y.z', roles: {role}));

void main() {
  String? redirect(SessionState s, String location, {bool seen = true}) =>
      resolveRedirect(session: s, onboardingSeen: seen, location: location);

  group('sesión desconocida', () {
    test('siempre muestra el splash', () {
      expect(
        redirect(const SessionUnknown(), AppRoutes.patientHome),
        AppRoutes.splash,
      );
      expect(redirect(const SessionUnknown(), AppRoutes.splash), isNull);
    });
  });

  group('sin sesión', () {
    const anon = SessionUnauthenticated();

    test('primera vez: onboarding', () {
      expect(
        redirect(anon, AppRoutes.login, seen: false),
        AppRoutes.onboarding,
      );
      expect(redirect(anon, AppRoutes.onboarding, seen: false), isNull);
    });

    test('las rutas públicas están permitidas', () {
      expect(redirect(anon, AppRoutes.login), isNull);
      expect(redirect(anon, AppRoutes.register), isNull);
      expect(redirect(anon, AppRoutes.forgotPassword), isNull);
    });

    test('las rutas privadas llevan al login', () {
      expect(redirect(anon, AppRoutes.patientHome), AppRoutes.login);
      expect(redirect(anon, AppRoutes.adminUsers), AppRoutes.login);
      expect(redirect(anon, AppRoutes.splash), AppRoutes.login);
    });
  });

  group('con sesión', () {
    test('desde splash o login va al inicio de su rol', () {
      expect(
        redirect(_as(UserRole.patient), AppRoutes.splash),
        AppRoutes.patientHome,
      );
      expect(
        redirect(_as(UserRole.doctor), AppRoutes.login),
        AppRoutes.doctorHome,
      );
      expect(
        redirect(_as(UserRole.admin), AppRoutes.onboarding),
        AppRoutes.adminHome,
      );
    });

    test('puede navegar dentro de su área', () {
      expect(
        redirect(_as(UserRole.patient), AppRoutes.patientAppointments),
        isNull,
      );
      expect(redirect(_as(UserRole.doctor), AppRoutes.doctorAgenda), isNull);
    });

    test('no puede entrar al área de otro rol', () {
      expect(
        redirect(_as(UserRole.patient), AppRoutes.adminUsers),
        AppRoutes.patientHome,
      );
      expect(
        redirect(_as(UserRole.doctor), AppRoutes.patientHome),
        AppRoutes.doctorHome,
      );
    });

    test('un prefijo parecido no cuenta como su área', () {
      // '/patientX' no pertenece a '/patient'
      expect(
        redirect(_as(UserRole.patient), '/patientX'),
        AppRoutes.patientHome,
      );
    });
  });
}
