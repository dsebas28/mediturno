import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/appointments_repository.dart';
import '../domain/appointment_models.dart';
import 'widgets/appointment_widgets.dart';

/// Mis citas (paciente): próximas e historial.
class MyAppointmentsScreen extends ConsumerStatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  ConsumerState<MyAppointmentsScreen> createState() =>
      _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends ConsumerState<MyAppointmentsScreen> {
  bool _upcoming = true;

  @override
  Widget build(BuildContext context) {
    final provider = _upcoming
        ? upcomingAppointmentsProvider
        : appointmentHistoryProvider;
    final value = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis citas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Próximas')),
                  ButtonSegment(value: false, label: Text('Historial')),
                ],
                selected: {_upcoming},
                onSelectionChanged: (s) => setState(() => _upcoming = s.first),
              ),
            ),
          ),
          Expanded(
            child: AsyncValueView(
              value: value,
              onRetry: () => ref.invalidate(provider),
              data: (items) => _AppointmentList(
                items: items,
                upcoming: _upcoming,
                onRefresh: () => ref.refresh(provider.future),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  const _AppointmentList({
    required this.items,
    required this.upcoming,
    required this.onRefresh,
  });

  final List<Appointment> items;
  final bool upcoming;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return MessageView(
        icon: upcoming ? Icons.event_available_rounded : Icons.history_rounded,
        title: upcoming
            ? 'No tienes citas próximas'
            : 'Aún no tienes historial',
        message: upcoming ? 'Busca un médico y reserva en pocos pasos.' : null,
        action: upcoming
            ? FilledButton.icon(
                onPressed: () => context.go(AppRoutes.patientDoctors),
                icon: const Icon(Icons.search_rounded),
                label: const Text('Buscar médico'),
              )
            : null,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) => AppointmentCard(
          appointment: items[i],
          onTap: () =>
              context.push(AppRoutes.patientAppointmentDetail(items[i].id)),
        ),
      ),
    );
  }
}
