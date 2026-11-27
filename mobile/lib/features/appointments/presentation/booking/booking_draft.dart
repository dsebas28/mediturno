import '../../domain/appointment_models.dart';

/// Datos de una reserva en curso, que pasan de la selección de horario a la confirmación.
class BookingDraft {
  const BookingDraft({
    required this.doctorId,
    required this.doctorName,
    required this.specialtyId,
    required this.specialtyName,
    required this.slot,
    this.rescheduleOf,
  });

  final int doctorId;
  final String doctorName;
  final int specialtyId;
  final String specialtyName;
  final TimeSlot slot;

  /// Si no es null, se trata de una reprogramación de esa cita.
  final Appointment? rescheduleOf;

  bool get isReschedule => rescheduleOf != null;
}
