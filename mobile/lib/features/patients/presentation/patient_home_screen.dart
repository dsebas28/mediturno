import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/components/brand_header.dart';
import '../../../shared/widgets/section_header.dart';
import '../../appointments/data/appointments_repository.dart';
import '../../appointments/presentation/widgets/appointment_widgets.dart';
import '../../doctors/data/doctors_repository.dart';
import '../../doctors/presentation/widgets/doctor_card.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../specialties/data/specialties_repository.dart';
import '../../specialties/presentation/specialties_screen.dart';
import '../data/patients_repository.dart';

/// Dashboard del paciente.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(myPatientProfileProvider)
      ..invalidate(specialtiesProvider)
      ..invalidate(featuredDoctorsProvider)
      ..invalidate(upcomingAppointmentsProvider)
      ..invalidate(unreadCountProvider);
    await ref.read(featuredDoctorsProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myPatientProfileProvider);
    final popular = ref.watch(popularSpecialtiesProvider);
    final featured = ref.watch(featuredDoctorsProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ------------------------------------------------------------ cabecera
            BrandHeader(
              overline: Formatters.greeting(),
              title: profile.value?.firstName ?? '',
              subtitle: '¿Cómo te sientes hoy?',
              trailing: HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notificaciones',
                badge: unread,
                onPressed: () => context.go(AppRoutes.patientNotifications),
              ),
              bottom: _SearchPill(
                onTap: () => context.push(AppRoutes.patientDoctors),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xl,
                AppSpacing.screen,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ------------------------------------------------------ próxima cita
                  const _NextAppointmentCard(),
                  const SizedBox(height: AppSpacing.xl),

                  // ------------------------------------------------------ accesos rápidos
                  Row(
                    children: [
                      _QuickAction(
                        icon: Icons.medical_services_rounded,
                        label: 'Especialidades',
                        color: AppColors.brandBlue,
                        onTap: () => context.push(AppRoutes.patientSpecialties),
                      ),
                      _QuickAction(
                        icon: Icons.person_search_rounded,
                        label: 'Médicos',
                        color: AppColors.teal,
                        onTap: () => context.push(AppRoutes.patientDoctors),
                      ),
                      _QuickAction(
                        icon: Icons.event_note_rounded,
                        label: 'Mis citas',
                        color: const Color(0xFF7B61FF),
                        onTap: () => context.go(AppRoutes.patientAppointments),
                      ),
                      _QuickAction(
                        icon: Icons.notifications_active_rounded,
                        label: 'Avisos',
                        color: AppColors.warning,
                        onTap: () => context.go(AppRoutes.patientNotifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ------------------------------------------------------ especialidades
                  SectionHeader(
                    title: 'Especialidades populares',
                    actionLabel: 'Ver todas',
                    onAction: () => context.push(AppRoutes.patientSpecialties),
                  ),
                  SizedBox(
                    height: 150,
                    child: popular.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => const Text(
                        'No fue posible cargar las especialidades.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      data: (items) => ListView.separated(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (context, i) => SizedBox(
                          width: 140,
                          child: SpecialtyCard(
                            specialty: items[i],
                            compact: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ------------------------------------------------------ médicos
                  SectionHeader(
                    title: 'Médicos destacados',
                    actionLabel: 'Ver todos',
                    onAction: () => context.push(AppRoutes.patientDoctors),
                  ),
                  featured.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => const Text(
                      'No fue posible cargar los médicos.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    data: (doctors) => Column(
                      children: [
                        for (final d in doctors)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: DoctorCard(doctor: d),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Buscador "falso" dentro de la cabecera: abre la pantalla de búsqueda.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 15,
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: AppColors.primary),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Busca un médico o especialidad',
                  style: TextStyle(color: AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.tune_rounded, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta destacada con la próxima cita (o invitación a reservar si no hay ninguna).
class _NextAppointmentCard extends ConsumerWidget {
  const _NextAppointmentCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingAppointmentsProvider);
    final next = upcoming.value?.firstOrNull;

    final String title;
    final String subtitle;
    final VoidCallback onTap;
    if (next != null) {
      title =
          '${AppointmentFormat.shortDate(next.start)} · ${AppointmentFormat.time(next.start)}';
      subtitle =
          'Dr(a). ${next.doctor.fullName} · ${next.specialty.name} · ${next.status.label}';
      onTap = () => context.push(AppRoutes.patientAppointmentDetail(next.id));
    } else {
      title = upcoming.isLoading
          ? 'Cargando tus citas…'
          : 'No tienes citas próximas';
      subtitle = 'Busca un médico y reserva en pocos pasos.';
      onTap = () => context.push(AppRoutes.patientDoctors);
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF0A4E9A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppColors.softShadow(0.25),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -30,
                child: Icon(
                  Icons.event_available_rounded,
                  size: 130,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.tealBright, AppColors.teal],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.event_available_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tu próxima cita',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppColors.softShadow(0.08),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
