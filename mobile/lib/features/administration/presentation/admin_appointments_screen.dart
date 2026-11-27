import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/paged_list_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../../appointments/domain/appointment_models.dart';
import '../../appointments/presentation/widgets/appointment_widgets.dart';
import '../data/admin_repository.dart';
import 'widgets/admin_widgets.dart';

/// Todas las citas, con filtros por estado, rango de fechas y paciente.
class AdminAppointmentsScreen extends ConsumerStatefulWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  ConsumerState<AdminAppointmentsScreen> createState() =>
      _AdminAppointmentsScreenState();
}

class _AdminAppointmentsScreenState
    extends ConsumerState<AdminAppointmentsScreen> {
  AppointmentStatus? _status;
  String _query = '';
  DateTimeRange? _range;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _range,
      helpText: 'Rango de fechas',
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(adminListsVersionProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citas'),
        actions: [
          IconButton(
            tooltip: 'Filtrar por fechas',
            onPressed: _pickRange,
            icon: Icon(
              _range == null
                  ? Icons.date_range_outlined
                  : Icons.date_range_rounded,
              color: _range == null ? null : AppColors.primary,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminSearchField(
                  hint: 'Paciente: nombre o documento',
                  onChanged: (q) => setState(() => _query = q),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilterChipsRow<AppointmentStatus>(
                  options: AppointmentStatus.values,
                  selected: _status,
                  allLabel: 'Todas',
                  labelOf: (s) => s.label,
                  onSelected: (s) => setState(() => _status = s),
                ),
                if (_range != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: InputChip(
                      avatar: const Icon(Icons.date_range_rounded, size: 18),
                      label: Text(
                        '${AppointmentFormat.shortDate(_range!.start)} – '
                        '${AppointmentFormat.shortDate(_range!.end)}',
                      ),
                      onDeleted: () => setState(() => _range = null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Appointment>(
              key: ValueKey((_status, _query, _range, version)),
              fetch: (page) => ref
                  .read(adminRepositoryProvider)
                  .appointments(
                    status: _status,
                    query: _query,
                    from: _range?.start,
                    to: _range?.end,
                    page: page,
                  ),
              itemBuilder: (context, a) => _AdminAppointmentCard(
                appointment: a,
                onTap: () async {
                  await context.push(AppRoutes.adminAppointmentDetail(a.id));
                  // Al volver (p. ej. tras cancelarla) el listado refleja el nuevo estado.
                  ref.read(adminListsVersionProvider.notifier).bump();
                },
              ),
              empty: const MessageView(
                icon: Icons.event_busy_rounded,
                title: 'Sin citas',
                message: 'No hay citas con estos filtros.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Muestra a la vez paciente y médico (el administrador necesita ambos).
class _AdminAppointmentCard extends StatelessWidget {
  const _AdminAppointmentCard({required this.appointment, required this.onTap});

  final Appointment appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppointmentFormat.shortDate(a.start)} · '
                      '${AppointmentFormat.time(a.start)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  StatusChip(status: a.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _line(Icons.person_outline_rounded, a.patient.fullName),
              _line(
                Icons.medical_services_outlined,
                'Dr(a). ${a.doctor.fullName} · ${a.specialty.name}',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    ),
  );
}
