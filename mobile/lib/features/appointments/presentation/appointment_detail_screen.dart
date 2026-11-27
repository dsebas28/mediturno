import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/specialty_icon.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/appointments_repository.dart';
import '../domain/appointment_models.dart';
import 'widgets/appointment_widgets.dart';

/// Detalle de una cita. Las acciones visibles dependen de `actions` (calculado por el servidor
/// para el usuario actual), así la app no duplica las reglas de negocio.
/// Quién abre el detalle: decide qué datos se muestran (las acciones las decide el servidor).
enum AppointmentViewer { patient, doctor, admin }

class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    required this.viewer,
  });

  final int appointmentId;
  final AppointmentViewer viewer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(appointmentDetailProvider(appointmentId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de la cita')),
      body: AsyncValueView(
        value: detail,
        onRetry: () => ref.invalidate(appointmentDetailProvider(appointmentId)),
        data: (a) => _DetailBody(appointment: a, viewer: viewer),
      ),
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.appointment, required this.viewer});

  final Appointment appointment;
  final AppointmentViewer viewer;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _busy = false;

  Appointment get a => widget.appointment;

  Future<void> _run(Future<Appointment> Function() action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      invalidateAppointments(ref);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (reason == null) return;
    await _run(
      () =>
          ref.read(appointmentsRepositoryProvider).cancel(a.id, reason: reason),
      'Cita cancelada.',
    );
  }

  Future<void> _confirmAction(
    String title,
    String body,
    Future<void> Function() action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, continuar'),
          ),
        ],
      ),
    );
    if (ok == true) await action();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final actions = a.actions;
    final repo = ref.read(appointmentsRepositoryProvider);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        Row(
          children: [
            StatusChip(status: a.status),
            const Spacer(),
            Text(
              'Cita #${a.id}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(AppointmentFormat.date(a.start), style: textTheme.titleLarge),
        Text(
          AppointmentFormat.range(a),
          style: textTheme.titleMedium?.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: SpecialtyBadge(
                  id: a.specialty.id,
                  icon: a.specialty.icon,
                  size: 40,
                ),
                title: Text('Dr(a). ${a.doctor.fullName}'),
                subtitle: Text(a.specialty.name),
              ),
              if (a.reason != null) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notes_rounded),
                  title: const Text('Motivo de consulta'),
                  subtitle: Text(a.reason!),
                ),
              ],
              if (a.status == AppointmentStatus.cancelled) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.cancel_outlined,
                    color: AppColors.error,
                  ),
                  title: Text('Cancelada por ${_who(a.cancelledBy)}'),
                  subtitle: a.cancellationReason == null
                      ? null
                      : Text(a.cancellationReason!),
                ),
              ],
            ],
          ),
        ),
        if (widget.viewer != AppointmentViewer.patient) ...[
          const SizedBox(height: AppSpacing.lg),
          _PatientCard(patient: a.patient),
        ],
        // La información clínica solo la ven el paciente y su médico (Ley 1581).
        if (a.hasMedicalRecord && widget.viewer == AppointmentViewer.admin) ...[
          const SizedBox(height: AppSpacing.lg),
          const Row(
            children: [
              Icon(Icons.lock_outline_rounded, color: AppColors.textMuted),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Tiene registro de atención. Por privacidad, solo lo ven el '
                  'paciente y su médico tratante.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ],
        if (a.hasMedicalRecord && widget.viewer != AppointmentViewer.admin) ...[
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => context.push(
              widget.viewer == AppointmentViewer.doctor
                  ? AppRoutes.doctorMedicalRecord(a.id)
                  : AppRoutes.patientMedicalRecord(a.id),
            ),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Ver registro de atención'),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        if (_busy) const Center(child: CircularProgressIndicator()),
        if (!_busy) ...[
          if (actions.canConfirm)
            _ActionButton(
              label: 'Confirmar cita',
              icon: Icons.check_circle_outline_rounded,
              filled: true,
              onPressed: () =>
                  _run(() => repo.confirm(a.id), 'Cita confirmada.'),
            ),
          if (actions.canComplete)
            _ActionButton(
              label: 'Registrar atención',
              icon: Icons.assignment_turned_in_outlined,
              filled: true,
              onPressed: () =>
                  context.push(AppRoutes.doctorCompleteAppointment(a.id)),
            ),
          if (actions.canMarkNoShow)
            _ActionButton(
              label: 'Marcar inasistencia',
              icon: Icons.person_off_outlined,
              onPressed: () => _confirmAction(
                'Marcar inasistencia',
                'El paciente no asistió a la cita.',
                () => _run(
                  () => repo.markNoShow(a.id),
                  'Inasistencia registrada.',
                ),
              ),
            ),
          if (actions.canReschedule)
            _ActionButton(
              label: 'Reprogramar',
              icon: Icons.edit_calendar_rounded,
              onPressed: () => context.push(AppRoutes.patientReschedule(a.id)),
            ),
          if (actions.canCancel)
            _ActionButton(
              label: 'Cancelar cita',
              icon: Icons.cancel_outlined,
              danger: true,
              onPressed: _cancel,
            ),
          if (widget.viewer == AppointmentViewer.patient &&
              a.status.isActive &&
              !actions.canCancel)
            const Text(
              'Esta cita ya no puede cancelarse ni reprogramarse desde la app '
              '(faltan menos de 2 horas).',
              style: TextStyle(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
        ],
      ],
    );
  }

  static String _who(String? by) => switch (by) {
    'PATIENT' => 'el paciente',
    'DOCTOR' => 'el médico',
    'ADMIN' => 'administración',
    _ => '—',
  };
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final child = filled
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
            style: danger
                ? OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  )
                : null,
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: child,
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient});

  final AppointmentPatient patient;

  @override
  Widget build(BuildContext context) {
    String orDash(String? v) => v == null || v.isEmpty ? '—' : v;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paciente', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              patient.fullName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${patient.documentType?.code ?? ''} ${patient.documentNumber ?? ''}'
                  .trim(),
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Teléfono: ${orDash(patient.phone)}'),
            Text('EPS: ${orDash(patient.eps)}'),
            Text('Nacimiento: ${orDash(patient.birthDate)}'),
          ],
        ),
      ),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancelar cita'),
      content: TextField(
        controller: _reason,
        maxLength: 500,
        decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.pop(context, _reason.text),
          child: const Text('Cancelar cita'),
        ),
      ],
    );
  }
}
