import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/administration/presentation/admin_appointments_screen.dart';
import '../../features/administration/presentation/admin_dashboard_screen.dart';
import '../../features/administration/presentation/admin_doctors_screen.dart';
import '../../features/administration/presentation/admin_patients_screen.dart';
import '../../features/administration/presentation/admin_profile_screen.dart';
import '../../features/administration/presentation/admin_specialties_screen.dart';
import '../../features/administration/presentation/admin_users_screen.dart';
import '../../features/administration/presentation/broadcast_screen.dart';
import '../../features/appointments/presentation/appointment_detail_screen.dart';
import '../../features/appointments/presentation/booking/book_appointment_screen.dart';
import '../../features/appointments/presentation/booking/booking_draft.dart';
import '../../features/appointments/presentation/booking/confirm_booking_screen.dart';
import '../../features/appointments/presentation/booking/reschedule_screen.dart';
import '../../features/appointments/presentation/doctor/complete_appointment_screen.dart';
import '../../features/appointments/presentation/doctor/doctor_agenda_screen.dart';
import '../../features/appointments/presentation/doctor/doctor_patients_screen.dart';
import '../../features/appointments/presentation/medical_record_screen.dart';
import '../../features/appointments/presentation/my_appointments_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/onboarding_screen.dart';
import '../../features/authentication/presentation/privacy_policy_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/session_controller.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/doctors/presentation/doctor_detail_screen.dart';
import '../../features/doctors/presentation/doctor_role/doctor_availability_screen.dart';
import '../../features/doctors/presentation/doctor_role/doctor_home_screen.dart';
import '../../features/doctors/presentation/doctor_role/doctor_profile_screen.dart';
import '../../features/doctors/presentation/doctor_role/doctor_schedules_screen.dart';
import '../../features/doctors/presentation/doctor_role/edit_doctor_profile_screen.dart';
import '../../features/doctors/presentation/doctor_search_screen.dart';
import '../../features/notifications/presentation/notification_settings_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/notifications/push/push_coordinator.dart';
import '../../features/patients/presentation/edit_patient_profile_screen.dart';
import '../../features/patients/presentation/patient_home_screen.dart';
import '../../features/patients/presentation/patient_profile_screen.dart';
import '../../features/profile/presentation/sessions_screen.dart';
import '../../features/specialties/presentation/specialties_screen.dart';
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
    showsUnreadBadge: true,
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
    label: 'Horarios',
    icon: Icons.schedule_outlined,
    selectedIcon: Icons.schedule_rounded,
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

GoRoute _screen(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  builder: (context, state) => build(state),
  routes: routes,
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

/// Id numérico de la ruta (:id); -1 si no es válido (la API responderá 404).
int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') ?? -1;

/// Notifica a GoRouter que debe re-evaluar [resolveRedirect] cuando cambia la sesión.
class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref
    ..listen(sessionControllerProvider, (_, _) => refresh.refresh())
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      session: ref.read(sessionControllerProvider),
      onboardingSeen: ref.read(appPreferencesProvider).onboardingSeen,
      location: state.matchedLocation,
    ),
    routes: [
      // ------------------------------------------------------------ públicas
      _screen(AppRoutes.splash, (_) => const SplashScreen()),
      _screen(AppRoutes.onboarding, (_) => const OnboardingScreen()),
      _screen(AppRoutes.login, (_) => const LoginScreen()),
      _screen(AppRoutes.register, (_) => const RegisterScreen()),
      _screen(AppRoutes.forgotPassword, (_) => const ForgotPasswordScreen()),
      _screen(AppRoutes.privacyPolicy, (_) => const PrivacyPolicyScreen()),

      // ------------------------------------------------------------ paciente
      _roleShell(_patientTabs, [
        _screen(
          AppRoutes.patientHome,
          (_) => const PatientHomeScreen(),
          routes: [
            _screen('specialties', (_) => const SpecialtiesScreen()),
            _screen(
              'doctors',
              (state) => DoctorSearchScreen(
                initialSpecialtyId: int.tryParse(
                  state.uri.queryParameters['specialtyId'] ?? '',
                ),
              ),
              routes: [
                _screen(
                  ':id',
                  (state) => DoctorDetailScreen(doctorId: _id(state)),
                  routes: [
                    _screen(
                      'book',
                      (state) => BookAppointmentScreen(
                        doctorId: _id(state),
                        confirmRoute: AppRoutes.patientBookConfirm(_id(state)),
                      ),
                      routes: [
                        _screen(
                          'confirm',
                          (state) => ConfirmBookingScreen(
                            draft: state.extra as BookingDraft?,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        _screen(
          AppRoutes.patientAppointments,
          (_) => const MyAppointmentsScreen(),
          routes: [
            _screen(
              ':id',
              (state) => AppointmentDetailScreen(
                appointmentId: _id(state),
                viewer: AppointmentViewer.patient,
              ),
              routes: [
                _screen(
                  'reschedule',
                  (state) => RescheduleScreen(appointmentId: _id(state)),
                  routes: [
                    _screen(
                      'confirm',
                      (state) => ConfirmBookingScreen(
                        draft: state.extra as BookingDraft?,
                      ),
                    ),
                  ],
                ),
                _screen(
                  'record',
                  (state) => MedicalRecordScreen(appointmentId: _id(state)),
                ),
              ],
            ),
          ],
        ),
        _screen(
          AppRoutes.patientNotifications,
          (_) => const NotificationsScreen(
            appointmentRoute: AppRoutes.patientAppointmentDetail,
            settingsRoute: AppRoutes.patientNotificationSettings,
          ),
          routes: [
            _screen('settings', (_) => const NotificationSettingsScreen()),
          ],
        ),
        _screen(
          AppRoutes.patientProfile,
          (_) => const PatientProfileScreen(),
          routes: [
            _screen('edit', (_) => const EditPatientProfileScreen()),
            _screen('sessions', (_) => const SessionsScreen()),
          ],
        ),
      ]),

      // ------------------------------------------------------------ médico
      _roleShell(_doctorTabs, [
        _screen(
          AppRoutes.doctorHome,
          (_) => const DoctorHomeScreen(),
          routes: [
            _screen(
              'notifications',
              (_) => const NotificationsScreen(
                appointmentRoute: AppRoutes.doctorAppointmentDetail,
                settingsRoute: AppRoutes.doctorNotificationSettings,
              ),
              routes: [
                _screen('settings', (_) => const NotificationSettingsScreen()),
              ],
            ),
          ],
        ),
        _screen(
          AppRoutes.doctorAgenda,
          (_) => const DoctorAgendaScreen(),
          routes: [
            _screen(
              ':id',
              (state) => AppointmentDetailScreen(
                appointmentId: _id(state),
                viewer: AppointmentViewer.doctor,
              ),
              routes: [
                _screen(
                  'complete',
                  (state) =>
                      CompleteAppointmentScreen(appointmentId: _id(state)),
                ),
                _screen(
                  'record',
                  (state) => MedicalRecordScreen(appointmentId: _id(state)),
                ),
              ],
            ),
          ],
        ),
        _screen(AppRoutes.doctorPatients, (_) => const DoctorPatientsScreen()),
        _screen(
          AppRoutes.doctorSchedules,
          (_) => const DoctorSchedulesScreen(),
          routes: [
            _screen('availability', (_) => const DoctorAvailabilityScreen()),
          ],
        ),
        _screen(
          AppRoutes.doctorProfile,
          (_) => const DoctorProfileScreen(),
          routes: [
            _screen('edit', (_) => const EditDoctorProfileScreen()),
            _screen('sessions', (_) => const SessionsScreen()),
          ],
        ),
      ]),

      // ------------------------------------------------------------ administrador
      _roleShell(_adminTabs, [
        _screen(
          AppRoutes.adminHome,
          (_) => const AdminDashboardScreen(),
          routes: [
            _screen(
              'doctors',
              (_) => const AdminDoctorsScreen(),
              routes: [
                _screen('new', (_) => const AdminDoctorFormScreen()),
                _screen(
                  ':id',
                  (state) => AdminDoctorFormScreen(doctorId: _id(state)),
                ),
              ],
            ),
            _screen(
              'patients',
              (_) => const AdminPatientsScreen(),
              routes: [
                _screen('new', (_) => const AdminPatientFormScreen()),
                _screen(
                  ':id',
                  (state) => AdminPatientFormScreen(patientId: _id(state)),
                ),
              ],
            ),
            _screen('specialties', (_) => const AdminSpecialtiesScreen()),
            _screen('broadcast', (_) => const BroadcastScreen()),
          ],
        ),
        _screen(AppRoutes.adminUsers, (_) => const AdminUsersScreen()),
        _screen(
          AppRoutes.adminAppointments,
          (_) => const AdminAppointmentsScreen(),
          routes: [
            _screen(
              ':id',
              (state) => AppointmentDetailScreen(
                appointmentId: _id(state),
                viewer: AppointmentViewer.admin,
              ),
            ),
          ],
        ),
        _screen(
          AppRoutes.adminProfile,
          (_) => const AdminProfileScreen(),
          routes: [
            _screen('sessions', (_) => const SessionsScreen()),
            _screen('notifications', (_) => const NotificationSettingsScreen()),
          ],
        ),
      ]),
    ],
  );
  routerForPush = router;
  ref.onDispose(router.dispose);
  return router;
});
