import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/onboarding_screen.dart';
import '../../features/authentication/presentation/session_controller.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../shared/components/pending_feature_screen.dart';
import '../../shared/components/role_shell.dart';
import '../storage/app_preferences.dart';
import 'app_routes.dart';

/// Pestañas de cada rol.
const _patientTabs = [
  ShellDestination(
    label: 'Inicio',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  ShellDestination(
    label: 'Citas',
    icon: Icons.event_note_outlined,
    selectedIcon: Icons.event_note_rounded,
  ),
  ShellDestination(
    label: 'Avisos',
    icon: Icons.notifications_none_rounded,
    selectedIcon: Icons.notifications_rounded,
  ),
  ShellDestination(
    label: 'Perfil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

const _doctorTabs = [
  ShellDestination(
    label: 'Inicio',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  ShellDestination(
    label: 'Agenda',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month_rounded,
  ),
  ShellDestination(
    label: 'Pacientes',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups_rounded,
  ),
  ShellDestination(
    label: 'Perfil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

const _adminTabs = [
  ShellDestination(
    label: 'Panel',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
  ),
  ShellDestination(
    label: 'Usuarios',
    icon: Icons.manage_accounts_outlined,
    selectedIcon: Icons.manage_accounts_rounded,
  ),
  ShellDestination(
    label: 'Citas',
    icon: Icons.event_note_outlined,
    selectedIcon: Icons.event_note_rounded,
  ),
  ShellDestination(
    label: 'Perfil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

/// Ruta provisional de una pestaña cuya pantalla llega en una fase posterior.
GoRoute _pending(String path, String title, int phase, {Widget? action}) =>
    GoRoute(
      path: path,
      builder: (context, state) =>
          PendingFeatureScreen(title: title, phase: phase, action: action),
    );

StatefulShellRoute _roleShell(
  List<ShellDestination> tabs,
  List<GoRoute> routes,
) => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) =>
      RoleShell(navigationShell: shell, destinations: tabs),
  branches: [
    for (final route in routes) StatefulShellBranch(routes: [route]),
  ],
);

/// Notifica a GoRouter que debe re-evaluar [resolveRedirect] cuando cambia la sesión.
class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.refresh())
    ..onDispose(refresh.dispose);

  final logout = Consumer(
    builder: (context, ref, _) => OutlinedButton.icon(
      onPressed: () => ref.read(sessionControllerProvider.notifier).end(),
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Cerrar sesión'),
    ),
  );

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      session: ref.read(sessionControllerProvider),
      onboardingSeen: ref.read(appPreferencesProvider).onboardingSeen,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      _pending(AppRoutes.login, 'Inicio de sesión', 6),
      _pending(AppRoutes.register, 'Registro', 6),
      _pending(AppRoutes.forgotPassword, 'Recuperar contraseña', 6),
      _roleShell(_patientTabs, [
        _pending(AppRoutes.patientHome, 'Inicio', 7),
        _pending(AppRoutes.patientAppointments, 'Mis citas', 8),
        _pending(AppRoutes.patientNotifications, 'Notificaciones', 9),
        _pending(AppRoutes.patientProfile, 'Perfil', 7, action: logout),
      ]),
      _roleShell(_doctorTabs, [
        _pending(AppRoutes.doctorHome, 'Inicio', 7),
        _pending(AppRoutes.doctorAgenda, 'Agenda', 8),
        _pending(AppRoutes.doctorPatients, 'Pacientes', 8),
        _pending(AppRoutes.doctorProfile, 'Perfil', 7, action: logout),
      ]),
      _roleShell(_adminTabs, [
        _pending(AppRoutes.adminHome, 'Panel', 10),
        _pending(AppRoutes.adminUsers, 'Usuarios', 10),
        _pending(AppRoutes.adminAppointments, 'Citas', 10),
        _pending(AppRoutes.adminProfile, 'Perfil', 10, action: logout),
      ]),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
