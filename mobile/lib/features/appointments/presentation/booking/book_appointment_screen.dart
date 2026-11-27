import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/legacy_material_bridge.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../doctors/data/doctors_repository.dart';
import '../../../doctors/domain/doctor_models.dart';
import '../../data/appointments_repository.dart';
import '../../domain/appointment_models.dart';
import '../widgets/appointment_widgets.dart';
import 'booking_draft.dart';

/// Calendario de disponibilidad + selección de horario. También se usa para reprogramar.
class BookAppointmentScreen extends ConsumerWidget {
  const BookAppointmentScreen({
    super.key,
    required this.doctorId,
    required this.confirmRoute,
    this.rescheduleOf,
  });

  final int doctorId;

  /// Ruta de la pantalla de confirmación (recibe un [BookingDraft] como `extra`).
  final String confirmRoute;
  final Appointment? rescheduleOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctor = ref.watch(doctorDetailProvider(doctorId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          rescheduleOf == null ? 'Reservar cita' : 'Reprogramar cita',
        ),
      ),
      body: AsyncValueView(
        value: doctor,
        onRetry: () => ref.invalidate(doctorDetailProvider(doctorId)),
        data: (d) => _BookingBody(
          doctor: d,
          confirmRoute: confirmRoute,
          rescheduleOf: rescheduleOf,
        ),
      ),
    );
  }
}

class _BookingBody extends ConsumerStatefulWidget {
  const _BookingBody({
    required this.doctor,
    required this.confirmRoute,
    this.rescheduleOf,
  });

  final DoctorDetail doctor;
  final String confirmRoute;
  final Appointment? rescheduleOf;

  @override
  ConsumerState<_BookingBody> createState() => _BookingBodyState();
}

class _BookingBodyState extends ConsumerState<_BookingBody> {
  static const _windowDays = 31; // máximo que admite la API por consulta
  static const _horizonDays = 60;

  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _focused = _today;
  DateTime? _selectedDay;
  TimeSlot? _selectedSlot;
  late int? _specialtyId =
      widget.rescheduleOf?.specialty.id ??
      (widget.doctor.specialties.length == 1
          ? widget.doctor.specialties.first.id
          : null);

  DateTime get _lastDay => _today.add(const Duration(days: _horizonDays));

  /// Ventana consultada: desde el inicio del mes visible (o hoy) hasta 30 días después.
  DateRange get _window {
    final monthStart = DateTime(_focused.year, _focused.month);
    final from = monthStart.isBefore(_today) ? _today : monthStart;
    final to = from.add(const Duration(days: _windowDays - 1));
    return (from: from, to: to.isAfter(_lastDay) ? _lastDay : to);
  }

  void _continue() {
    final specialty = widget.doctor.specialties.firstWhere(
      (s) => s.id == _specialtyId,
    );
    context.push(
      widget.confirmRoute,
      extra: BookingDraft(
        doctorId: widget.doctor.id,
        doctorName: widget.doctor.fullName,
        specialtyId: specialty.id,
        specialtyName: specialty.name,
        slot: _selectedSlot!,
        rescheduleOf: widget.rescheduleOf,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final key = (doctorId: widget.doctor.id, range: _window);
    final availability = ref.watch(availabilityProvider(key));
    final days = {
      for (final d in availability.value ?? const <AvailabilityDay>[])
        DateUtils.dateOnly(d.day): d.slots,
    };
    final slots = _selectedDay == null
        ? const <TimeSlot>[]
        : days[_selectedDay] ?? const [];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              Text(
                'Dr(a). ${widget.doctor.fullName}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.rescheduleOf == null &&
                  widget.doctor.specialties.length > 1) ...[
                const Text(
                  'Especialidad',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final s in widget.doctor.specialties)
                      ChoiceChip(
                        label: Text(s.name),
                        selected: _specialtyId == s.id,
                        onSelected: (_) => setState(() => _specialtyId = s.id),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: LegacyMaterialBridge(
                    child: TableCalendar<TimeSlot>(
                      locale: 'es_CO',
                      firstDay: _today,
                      lastDay: _lastDay,
                      focusedDay: _focused,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Mes',
                      },
                      headerStyle: const HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                      ),
                      selectedDayPredicate: (day) =>
                          isSameDay(day, _selectedDay),
                      enabledDayPredicate: (day) =>
                          days.containsKey(DateUtils.dateOnly(day)),
                      eventLoader: (day) =>
                          days[DateUtils.dateOnly(day)] ?? const [],
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          border: Border.all(color: AppColors.primary),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: const TextStyle(
                          color: AppColors.primary,
                        ),
                        selectedDecoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        markerDecoration: const BoxDecoration(
                          color: AppColors.teal,
                          shape: BoxShape.circle,
                        ),
                        markersMaxCount: 1,
                        disabledTextStyle: const TextStyle(
                          color: Color(0xFFBFC6D1),
                        ),
                      ),
                      onDaySelected: (selected, focused) => setState(() {
                        _selectedDay = DateUtils.dateOnly(selected);
                        _focused = focused;
                        _selectedSlot = null;
                      }),
                      onPageChanged: (focused) => setState(() {
                        _focused = focused;
                        _selectedDay = null;
                        _selectedSlot = null;
                      }),
                    ),
                  ),
                ),
              ),
              if (availability.isLoading)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (availability.hasError)
                ErrorView(
                  message: 'No fue posible cargar la disponibilidad.',
                  onRetry: () => ref.invalidate(availabilityProvider(key)),
                ),
              if (!availability.isLoading &&
                  !availability.hasError &&
                  days.isEmpty)
                const MessageView(
                  icon: Icons.event_busy_rounded,
                  title: 'Sin turnos en estas fechas',
                  message: 'Prueba con el mes siguiente.',
                ),
              const SizedBox(height: AppSpacing.lg),
              if (_selectedDay != null) ...[
                Text(
                  AppointmentFormat.date(_selectedDay!),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                _SlotGroups(
                  slots: slots,
                  selected: _selectedSlot,
                  onSelected: (slot) => setState(() => _selectedSlot = slot),
                ),
              ] else if (days.isNotEmpty)
                const Text(
                  'Elige un día resaltado para ver los horarios disponibles.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              onPressed: _selectedSlot != null && _specialtyId != null
                  ? _continue
                  : null,
              child: Text(
                _specialtyId == null
                    ? 'Elige una especialidad'
                    : _selectedSlot == null
                    ? 'Elige un horario'
                    : 'Continuar · ${AppointmentFormat.time(_selectedSlot!.start)}',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Turnos del día agrupados en mañana / tarde / noche.
class _SlotGroups extends StatelessWidget {
  const _SlotGroups({
    required this.slots,
    required this.selected,
    required this.onSelected,
  });

  final List<TimeSlot> slots;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelected;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<TimeSlot>>{
      'Mañana': slots.where((s) => s.start.hour < 12).toList(),
      'Tarde': slots
          .where((s) => s.start.hour >= 12 && s.start.hour < 18)
          .toList(),
      'Noche': slots.where((s) => s.start.hour >= 18).toList(),
    }..removeWhere((_, list) => list.isEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in groups.entries) ...[
          Text(entry.key, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: AppSpacing.sm),
          // Chips de ancho natural: el Wrap los reparte en filas según el ancho de la pantalla.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final slot in entry.value)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text(AppointmentFormat.time(slot.start)),
                  selected: selected?.startAt == slot.startAt,
                  onSelected: (_) => onSelected(slot),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}
