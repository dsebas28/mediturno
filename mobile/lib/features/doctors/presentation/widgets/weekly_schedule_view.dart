import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/doctor_models.dart';

/// Horario semanal agrupado por día (lunes a domingo).
class WeeklyScheduleView extends StatelessWidget {
  const WeeklyScheduleView({super.key, required this.slots});

  final List<WeeklySlot> slots;

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Text(
        'Este médico aún no ha publicado su horario de atención.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    final byDay = <int, List<WeeklySlot>>{};
    for (final slot in slots) {
      byDay.putIfAbsent(slot.dayOfWeek, () => []).add(slot);
    }
    final days = byDay.keys.toList()..sort();
    return Column(
      children: [
        for (final day in days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    Formatters.dayName(day),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final s in byDay[day]!)
                        Text(
                          Formatters.timeRange(s.startTime, s.endTime),
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
