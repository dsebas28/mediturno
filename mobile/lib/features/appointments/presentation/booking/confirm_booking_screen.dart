import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';
import '../../data/appointments_repository.dart';
import '../../domain/appointment_models.dart';
import '../widgets/appointment_widgets.dart';
import 'booking_draft.dart';

/// Resumen y confirmación de la reserva (o reprogramación). El servidor valida de nuevo el turno.
class ConfirmBookingScreen extends ConsumerStatefulWidget {
  const ConfirmBookingScreen({super.key, required this.draft});

  final BookingDraft? draft;

  @override
  ConsumerState<ConfirmBookingScreen> createState() =>
      _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends ConsumerState<ConfirmBookingScreen> {
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;
  bool _slotTaken = false;
  Appointment? _result;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm(BookingDraft draft) async {
    setState(() {
      _saving = true;
      _error = null;
      _slotTaken = false;
    });
    final repo = ref.read(appointmentsRepositoryProvider);
    try {
      final result = draft.isReschedule
          ? await repo.reschedule(draft.rescheduleOf!.id, draft.slot.startAt)
          : await repo.book(
              doctorId: draft.doctorId,
              specialtyId: draft.specialtyId,
              startAt: draft.slot.startAt,
              reason: _reason.text,
            );
      invalidateAppointments(ref);
      setState(() => _result = result);
    } on ApiException catch (e) {
      if (e.code == 'SLOT_UNAVAILABLE') {
        // Alguien tomó el turno mientras confirmabas: se refresca la disponibilidad.
        ref.invalidate(availabilityProvider);
      }
      setState(() {
        _error = e.message;
        _slotTaken = e.code == 'SLOT_UNAVAILABLE';
      });
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    if (draft == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MessageView(
          icon: Icons.error_outline_rounded,
          title: 'No hay una reserva en curso',
        ),
      );
    }
    if (_result != null) {
      return _SuccessView(
        appointment: _result!,
        rescheduled: draft.isReschedule,
      );
    }
    final start = draft.slot.start;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar cita')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (_error != null) FormErrorBanner(message: _error!),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Line(Icons.person_rounded, 'Dr(a). ${draft.doctorName}'),
                  _Line(Icons.medical_services_rounded, draft.specialtyName),
                  _Line(
                    Icons.calendar_today_rounded,
                    AppointmentFormat.date(start),
                  ),
                  _Line(Icons.schedule_rounded, AppointmentFormat.time(start)),
                  if (draft.isReschedule)
                    _Line(
                      Icons.history_rounded,
                      'Reemplaza tu cita del ${AppointmentFormat.shortDate(draft.rescheduleOf!.start)} '
                      'a las ${AppointmentFormat.time(draft.rescheduleOf!.start)}',
                    ),
                ],
              ),
            ),
          ),
          if (!draft.isReschedule) ...[
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _reason,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo de la consulta (opcional)',
                alignLabelWithHint: true,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Podrás cancelar o reprogramar hasta 2 horas antes de la cita.',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_slotTaken)
            OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('Elegir otro horario'),
            )
          else
            PrimaryButton(
              label: draft.isReschedule
                  ? 'Confirmar cambio'
                  : 'Confirmar reserva',
              loading: _saving,
              onPressed: () => _confirm(draft),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.appointment, required this.rescheduled});

  final Appointment appointment;
  final bool rescheduled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            children: [
              Expanded(
                child: MessageView(
                  icon: Icons.check_circle_rounded,
                  iconColor: AppColors.success,
                  title: rescheduled
                      ? '¡Cita reprogramada!'
                      : '¡Cita reservada!',
                  message:
                      '${AppointmentFormat.date(appointment.start)} a las '
                      '${AppointmentFormat.time(appointment.start)} con Dr(a). ${appointment.doctor.fullName}.\n'
                      'Queda pendiente de confirmación por el médico.',
                ),
              ),
              FilledButton(
                onPressed: () => context.go(
                  AppRoutes.patientAppointmentDetail(appointment.id),
                ),
                child: const Text('Ver mi cita'),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.patientHome),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
