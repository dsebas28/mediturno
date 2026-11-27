import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/legacy_material_bridge.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../data/appointments_repository.dart';
import '../../domain/appointment_models.dart';
import '../widgets/appointment_widgets.dart';

/// Agenda del médico: calendario (semana o mes) con las citas del día seleccionado.
class DoctorAgendaScreen extends ConsumerStatefulWidget {
  const DoctorAgendaScreen({super.key});

  @override
  ConsumerState<DoctorAgendaScreen> createState() => _DoctorAgendaScreenState();
}

class _DoctorAgendaScreenState extends ConsumerState<DoctorAgendaScreen> {
  CalendarFormat _format = CalendarFormat.week;
  DateTime _focused = DateUtils.dateOnly(DateTime.now());
  late DateTime _selected = _focused;

  /// Rango consultado: la semana visible o el mes visible (máximo 31 días en la API).
  DateRange get _range {
    if (_format == CalendarFormat.week) {
      final monday = _focused.subtract(Duration(days: _focused.weekday - 1));
      return (from: monday, to: monday.add(const Duration(days: 6)));
    }
    final first = DateTime(_focused.year, _focused.month);
    return (from: first, to: DateTime(_focused.year, _focused.month + 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    final agenda = ref.watch(doctorAgendaProvider(range));
    final all = agenda.value ?? const <Appointment>[];
    List<Appointment> on(DateTime day) =>
        all.where((a) => DateUtils.isSameDay(a.start, day)).toList();
    final today = on(_selected);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi agenda')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(doctorAgendaProvider(range).future),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: LegacyMaterialBridge(
                  child: TableCalendar<Appointment>(
                    locale: 'es_CO',
                    firstDay: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDay: DateTime.now().add(const Duration(days: 365)),
                    focusedDay: _focused,
                    calendarFormat: _format,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    availableCalendarFormats: const {
                      CalendarFormat.week: 'Semana',
                      CalendarFormat.month: 'Mes',
                    },
                    headerStyle: const HeaderStyle(titleCentered: true),
                    selectedDayPredicate: (day) => isSameDay(day, _selected),
                    eventLoader: (day) => on(day)
                        .where((a) => a.status != AppointmentStatus.cancelled)
                        .toList(),
                    calendarStyle: const CalendarStyle(
                      selectedDecoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: TextStyle(color: AppColors.primaryDark),
                      markerDecoration: BoxDecoration(
                        color: AppColors.teal,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 3,
                    ),
                    onFormatChanged: (f) => setState(() => _format = f),
                    onDaySelected: (selected, focused) => setState(() {
                      _selected = DateUtils.dateOnly(selected);
                      _focused = focused;
                    }),
                    onPageChanged: (focused) =>
                        setState(() => _focused = focused),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppointmentFormat.date(_selected),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            if (agenda.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (agenda.hasError)
              ErrorView(
                message: 'No fue posible cargar la agenda.',
                onRetry: () => ref.invalidate(doctorAgendaProvider(range)),
              )
            else if (today.isEmpty)
              const MessageView(
                icon: Icons.event_available_rounded,
                title: 'Sin citas este día',
              )
            else
              for (final a in today)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppointmentCard(
                    appointment: a,
                    showPatient: true,
                    onTap: () =>
                        context.push(AppRoutes.doctorAppointmentDetail(a.id)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
