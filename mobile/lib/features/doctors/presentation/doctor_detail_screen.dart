import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/specialty_icon.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../data/doctors_repository.dart';
import '../domain/doctor_models.dart';
import 'widgets/weekly_schedule_view.dart';

/// Perfil público del médico: especialidades, presentación y horario de atención.
class DoctorDetailScreen extends ConsumerWidget {
  const DoctorDetailScreen({super.key, required this.doctorId});

  final int doctorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(doctorDetailProvider(doctorId));
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil del médico')),
      body: AsyncValueView(
        value: detail,
        onRetry: () => ref.invalidate(doctorDetailProvider(doctorId)),
        data: (doctor) => _DoctorDetailBody(doctor: doctor),
      ),
      bottomNavigationBar: detail.hasValue
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FilledButton.icon(
                  onPressed: detail.value!.weeklySchedule.isEmpty
                      ? null
                      : () => context.push(AppRoutes.patientBook(doctorId)),
                  icon: const Icon(Icons.event_available_rounded),
                  label: Text(
                    detail.value!.weeklySchedule.isEmpty
                        ? 'Sin horario publicado'
                        : 'Reservar cita',
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _DoctorDetailBody extends StatelessWidget {
  const _DoctorDetailBody({required this.doctor});

  final DoctorDetail doctor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        Center(
          child: Column(
            children: [
              InitialsAvatar(
                firstName: doctor.firstName,
                lastName: doctor.lastName,
                radius: 44,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Dr(a). ${doctor.fullName}',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Registro médico ${doctor.licenseNumber}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final s in doctor.specialties)
              Chip(
                avatar: Icon(
                  SpecialtyIcons.of(s.icon),
                  size: 18,
                  color: SpecialtyIcons.colorFor(s.id),
                ),
                label: Text(s.name),
              ),
            Chip(
              avatar: const Icon(Icons.schedule_rounded, size: 18),
              label: Text('${doctor.consultationMinutes} min por consulta'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _Section(
          title: 'Presentación',
          child: Text(
            doctor.bio?.isNotEmpty == true
                ? doctor.bio!
                : 'Este médico aún no ha escrito su presentación.',
            style: textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: 'Horario de atención',
          child: WeeklyScheduleView(slots: doctor.weeklySchedule),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}
