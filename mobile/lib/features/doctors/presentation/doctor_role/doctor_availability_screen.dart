import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_call.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';
import '../../data/doctors_repository.dart';
import '../../domain/doctor_models.dart';
import 'schedule_form_sheet.dart' show slotOptions;

/// Bloqueos (vacaciones, congresos) y franjas extra en fechas concretas.
class DoctorAvailabilityScreen extends ConsumerWidget {
  const DoctorAvailabilityScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AvailabilityException item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(doctorsRepositoryProvider).deleteAvailability(item.id);
      ref.invalidate(myAvailabilityProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(myAvailabilityProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bloqueos y franjas extra')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => const _AvailabilityForm(),
          );
          if (saved == true) ref.invalidate(myAvailabilityProvider);
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar'),
      ),
      body: AsyncValueView(
        value: items,
        onRetry: () => ref.invalidate(myAvailabilityProvider),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.event_available_rounded,
              title: 'Sin excepciones en los próximos 90 días',
              message: 'Bloquea días de vacaciones o agrega franjas extraordinarias.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              96,
            ),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final item = list[i];
              final blocked = item.type == AvailabilityType.blocked;
              final hours = item.wholeDay
                  ? 'Todo el día'
                  : Formatters.timeRange(item.startTime!, item.endTime!);
              return Card(
                child: ListTile(
                  leading: Icon(
                    blocked
                        ? Icons.event_busy_rounded
                        : Icons.more_time_rounded,
                    color: blocked ? AppColors.error : AppColors.teal,
                  ),
                  title: Text(Formatters.longDate(item.date)),
                  subtitle: Text(
                    '${blocked ? 'Bloqueo' : 'Franja extra'} · $hours'
                    '${item.reason == null ? '' : '\n${item.reason}'}',
                  ),
                  isThreeLine: item.reason != null,
                  trailing: IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _delete(context, ref, item),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AvailabilityForm extends ConsumerStatefulWidget {
  const _AvailabilityForm();

  @override
  ConsumerState<_AvailabilityForm> createState() => _AvailabilityFormState();
}

class _AvailabilityFormState extends ConsumerState<_AvailabilityForm> {
  AvailabilityType _type = AvailabilityType.blocked;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  bool _wholeDay = true;
  TimeOfDay _start = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 0);
  int _slot = 30;
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  bool get _needsTimes => _type == AvailabilityType.extra || !_wholeDay;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked != null) setState(() => start ? _start = picked : _end = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(doctorsRepositoryProvider)
          .createAvailability(
            date: Formatters.isoDate(_date),
            type: _type,
            startTime: _needsTimes
                ? Formatters.hhmm(_start.hour, _start.minute)
                : null,
            endTime: _needsTimes
                ? Formatters.hhmm(_end.hour, _end.minute)
                : null,
            slotMinutes: _type == AvailabilityType.extra ? _slot : null,
            reason: _reason.text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nueva excepción',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_error != null) FormErrorBanner(message: _error!),
            SegmentedButton<AvailabilityType>(
              segments: const [
                ButtonSegment(
                  value: AvailabilityType.blocked,
                  label: Text('Bloqueo'),
                  icon: Icon(Icons.event_busy_rounded),
                ),
                ButtonSegment(
                  value: AvailabilityType.extra,
                  label: Text('Franja extra'),
                  icon: Icon(Icons.more_time_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded),
              label: Text(Formatters.shortDate(_date)),
            ),
            if (_type == AvailabilityType.blocked)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Todo el día'),
                value: _wholeDay,
                onChanged: (v) => setState(() => _wholeDay = v),
              ),
            if (_needsTimes) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(true),
                      child: Text(
                        'Desde ${Formatters.time(Formatters.hhmm(_start.hour, _start.minute))}',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(false),
                      child: Text(
                        'Hasta ${Formatters.time(Formatters.hhmm(_end.hour, _end.minute))}',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_type == AvailabilityType.extra) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: _slot,
                decoration: const InputDecoration(
                  labelText: 'Duración de cada turno',
                ),
                items: [
                  for (final m in slotOptions)
                    DropdownMenuItem(value: m, child: Text('$m minutos')),
                ],
                onChanged: (v) => setState(() => _slot = v ?? _slot),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _reason,
              maxLength: 255,
              decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(label: 'Guardar', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
