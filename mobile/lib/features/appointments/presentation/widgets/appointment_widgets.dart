import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/components/specialty_icon.dart';
import '../../domain/appointment_models.dart';

/// Formatos de fecha/hora de citas (hora del consultorio).
abstract final class AppointmentFormat {
  static String date(DateTime d) => DateFormat.yMMMMEEEEd('es_CO').format(d);
  static String shortDate(DateTime d) => DateFormat.MMMEd('es_CO').format(d);
  static String time(DateTime d) => DateFormat.jm('es_CO').format(d);
  static String range(Appointment a) => '${time(a.start)} – ${time(a.end)}';
}

Color statusColor(AppointmentStatus status) => switch (status) {
  AppointmentStatus.pending => AppColors.warning,
  AppointmentStatus.confirmed => AppColors.success,
  AppointmentStatus.completed => AppColors.primary,
  AppointmentStatus.cancelled => AppColors.error,
  AppointmentStatus.noShow => AppColors.textMuted,
};

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Tarjeta de cita. [showPatient] para la vista del médico; si no, muestra al médico.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
    this.showPatient = false,
  });

  final Appointment appointment;
  final VoidCallback onTap;
  final bool showPatient;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              _DateBox(date: a.start),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showPatient
                          ? a.patient.fullName
                          : 'Dr(a). ${a.doctor.fullName}',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          SpecialtyIcons.of(a.specialty.icon),
                          size: 14,
                          color: SpecialtyIcons.colorFor(a.specialty.id),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            a.specialty.name,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppointmentFormat.range(a),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusChip(status: a.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Text(
            DateFormat.MMM('es_CO')
                .format(date)
                .toUpperCase()
                .replaceAll('.', ''),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${date.day}',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
