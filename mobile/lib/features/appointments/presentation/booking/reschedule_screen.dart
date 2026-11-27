import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../data/appointments_repository.dart';
import 'book_appointment_screen.dart';

/// Carga la cita a reprogramar y abre el calendario del mismo médico.
class RescheduleScreen extends ConsumerWidget {
  const RescheduleScreen({super.key, required this.appointmentId});

  final int appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(appointmentDetailProvider(appointmentId));
    return value.hasValue
        ? BookAppointmentScreen(
            doctorId: value.value!.doctor.id,
            rescheduleOf: value.value,
            confirmRoute: AppRoutes.patientRescheduleConfirm(appointmentId),
          )
        : Scaffold(
            appBar: AppBar(title: const Text('Reprogramar cita')),
            body: AsyncValueView(
              value: value,
              onRetry: () =>
                  ref.invalidate(appointmentDetailProvider(appointmentId)),
              data: (_) => const SizedBox.shrink(),
            ),
          );
  }
}
