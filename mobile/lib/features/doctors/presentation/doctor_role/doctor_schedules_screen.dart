import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_call.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../data/doctors_repository.dart';
import '../../domain/doctor_models.dart';
import 'schedule_form_sheet.dart';

/// Gestión de franjas semanales del médico.
class DoctorSchedulesScreen extends ConsumerWidget {
  const DoctorSchedulesScreen({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, [
    WeeklySlot? slot,
  ]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ScheduleFormSheet(initial: slot),
    );
    if (saved == true) ref.invalidate(mySchedulesProvider);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    WeeklySlot slot,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar franja'),
        content: Text(
          '${Formatters.dayName(slot.dayOfWeek)} '
          '${Formatters.timeRange(slot.startTime, slot.endTime)}. '
          'Las citas ya reservadas no se cancelan automáticamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(doctorsRepositoryProvider).deleteSchedule(slot.id);
      ref.invalidate(mySchedulesProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedules = ref.watch(mySchedulesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis horarios'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.doctorAvailability),
            icon: const Icon(Icons.event_busy_rounded),
            label: const Text('Bloqueos'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva franja'),
      ),
      body: AsyncValueView(
        value: schedules,
        onRetry: () => ref.invalidate(mySchedulesProvider),
        data: (slots) {
          if (slots.isEmpty) {
            return const MessageView(
              icon: Icons.schedule_rounded,
              title: 'Aún no tienes franjas de atención',
              message: 'Crea tu primera franja para que los pacientes puedan reservar contigo.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              96, // espacio para el botón flotante
            ),
            children: [
              for (var day = 1; day <= 7; day++)
                if (slots.any((s) => s.dayOfWeek == day)) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.sm,
                    ),
                    child: Text(
                      Formatters.dayName(day),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final slot in slots.where((s) => s.dayOfWeek == day))
                    Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: const Icon(
                          Icons.access_time_rounded,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          Formatters.timeRange(slot.startTime, slot.endTime),
                        ),
                        subtitle: Text(
                          'Turnos de ${slot.slotMinutes} min'
                          '${slot.validTo == null ? '' : ' · hasta ${slot.validTo}'}',
                        ),
                        onTap: () => _openForm(context, ref, slot),
                        trailing: IconButton(
                          tooltip: 'Eliminar',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _delete(context, ref, slot),
                        ),
                      ),
                    ),
                ],
            ],
          );
        },
      ),
    );
  }
}
