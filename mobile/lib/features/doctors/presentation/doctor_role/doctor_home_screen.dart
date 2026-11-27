import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/brand_header.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../appointments/data/appointments_repository.dart';
import '../../../appointments/domain/appointment_models.dart';
import '../../../appointments/presentation/widgets/appointment_widgets.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../../data/doctors_repository.dart';
import '../widgets/weekly_schedule_view.dart';

/// Panel de inicio del médico: resumen del día, accesos y horario de atención.
class DoctorHomeScreen extends ConsumerWidget {
  const DoctorHomeScreen({super.key});

  static DateRange _today() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return (from: day, to: day);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myDoctorProfileProvider);
    final schedules = ref.watch(mySchedulesProvider);
    final today = ref.watch(doctorAgendaProvider(_today()));
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    final active = (today.value ?? const <Appointment>[])
        .where((a) => a.status.isActive)
        .toList();
    final pending = active
        .where((a) => a.status == AppointmentStatus.pending)
        .length;
    final next = active
        .where((a) => a.start.isAfter(DateTime.now()))
        .firstOrNull;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(myDoctorProfileProvider)
            ..invalidate(mySchedulesProvider)
            ..invalidate(doctorAgendaProvider)
            ..invalidate(unreadCountProvider);
          await ref.read(mySchedulesProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHeader(
              overline: Formatters.greeting(),
              title: profile.value == null
                  ? ''
                  : 'Dr(a). ${profile.value!.lastName}',
              subtitle: profile.value?.specialties
                  .map((s) => s.name)
                  .join(' · '),
              trailing: HeaderIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notificaciones',
                badge: unread,
                onPressed: () => context.push(AppRoutes.doctorNotifications),
              ),
              bottom: Row(
                children: [
                  _HeaderStat(value: '${active.length}', label: 'Citas hoy'),
                  const SizedBox(width: AppSpacing.md),
                  _HeaderStat(value: '$pending', label: 'Por confirmar'),
                  const SizedBox(width: AppSpacing.md),
                  _HeaderStat(
                    value: next == null
                        ? '—'
                        : AppointmentFormat.time(next.start),
                    label: 'Próxima',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'Mi agenda',
                          subtitle: 'Citas del día y la semana',
                          color: AppColors.brandBlue,
                          onTap: () => context.go(AppRoutes.doctorAgenda),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.event_busy_rounded,
                          title: 'Bloqueos',
                          subtitle: 'Vacaciones y extras',
                          color: AppColors.teal,
                          onTap: () =>
                              context.push(AppRoutes.doctorAvailability),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Mi horario de atención',
                    actionLabel: 'Gestionar',
                    onAction: () => context.go(AppRoutes.doctorSchedules),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: schedules.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, _) =>
                            const Text('No fue posible cargar tu horario.'),
                        data: (slots) => WeeklyScheduleView(slots: slots),
                      ),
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

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
