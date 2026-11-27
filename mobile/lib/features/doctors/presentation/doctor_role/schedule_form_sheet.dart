import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_call.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';
import '../../data/doctors_repository.dart';
import '../../domain/doctor_models.dart';

const slotOptions = [10, 15, 20, 30, 40, 45, 60];

/// Formulario (hoja inferior) para crear o editar una franja semanal.
/// Devuelve `true` al cerrarse si se guardó.
class ScheduleFormSheet extends ConsumerStatefulWidget {
  const ScheduleFormSheet({super.key, this.initial});

  final WeeklySlot? initial;

  @override
  ConsumerState<ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends ConsumerState<ScheduleFormSheet> {
  late int _day = widget.initial?.dayOfWeek ?? 1;
  late TimeOfDay _start = _parse(widget.initial?.startTime ?? '08:00');
  late TimeOfDay _end = _parse(widget.initial?.endTime ?? '12:00');
  late int _slot = slotOptions.contains(widget.initial?.slotMinutes)
      ? widget.initial!.slotMinutes
      : 30;
  bool _saving = false;
  String? _error;

  static TimeOfDay _parse(String hhmm) {
    final p = hhmm.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  static String _format(TimeOfDay t) => Formatters.hhmm(t.hour, t.minute);

  int get _minutes =>
      (_end.hour * 60 + _end.minute) - (_start.hour * 60 + _start.minute);

  String? get _localError {
    if (_minutes <= 0) {
      return 'La hora de fin debe ser posterior a la de inicio.';
    }
    if (_minutes < _slot) {
      return 'La franja debe durar al menos un turno completo.';
    }
    return null;
  }

  Future<void> _pick(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
      helpText: start ? 'Hora de inicio' : 'Hora de fin',
    );
    if (picked != null) {
      setState(() => start ? _start = picked : _end = picked);
    }
  }

  Future<void> _save() async {
    final local = _localError;
    if (local != null) {
      setState(() => _error = local);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(doctorsRepositoryProvider)
          .saveSchedule(
            id: widget.initial?.id,
            dayOfWeek: _day,
            startTime: _format(_start),
            endTime: _format(_end),
            slotMinutes: _slot,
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
    final slotsCount = _minutes > 0 ? _minutes ~/ _slot : 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.initial == null ? 'Nueva franja' : 'Editar franja',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_error != null) FormErrorBanner(message: _error!),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _day,
            decoration: const InputDecoration(labelText: 'Día'),
            items: [
              for (var d = 1; d <= 7; d++)
                DropdownMenuItem(value: d, child: Text(Formatters.dayName(d))),
            ],
            onChanged: (v) => setState(() => _day = v ?? _day),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(true),
                  icon: const Icon(Icons.login_rounded),
                  label: Text('Desde ${Formatters.time(_format(_start))}'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(false),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text('Hasta ${Formatters.time(_format(_end))}'),
                ),
              ),
            ],
          ),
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            slotsCount > 0
                ? '$slotsCount turnos disponibles en esta franja'
                : '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(label: 'Guardar', loading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
