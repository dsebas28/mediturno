import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/clinic_time.dart';
import '../../authentication/domain/document_type.dart';

part 'appointment_models.freezed.dart';
part 'appointment_models.g.dart';

enum AppointmentStatus {
  @JsonValue('PENDING')
  pending('Pendiente'),
  @JsonValue('CONFIRMED')
  confirmed('Confirmada'),
  @JsonValue('CANCELLED')
  cancelled('Cancelada'),
  @JsonValue('COMPLETED')
  completed('Atendida'),
  @JsonValue('NO_SHOW')
  noShow('No asistió');

  const AppointmentStatus(this.label);

  final String label;

  bool get isActive => this == pending || this == confirmed;
}

@freezed
abstract class AppointmentDoctor with _$AppointmentDoctor {
  const AppointmentDoctor._();

  const factory AppointmentDoctor({
    required int id,
    required String firstName,
    required String lastName,
  }) = _AppointmentDoctor;

  factory AppointmentDoctor.fromJson(Map<String, dynamic> json) =>
      _$AppointmentDoctorFromJson(json);

  String get fullName => '$firstName $lastName';
}

@freezed
abstract class AppointmentSpecialty with _$AppointmentSpecialty {
  const factory AppointmentSpecialty({
    required int id,
    required String name,
    String? icon,
  }) = _AppointmentSpecialty;

  factory AppointmentSpecialty.fromJson(Map<String, dynamic> json) =>
      _$AppointmentSpecialtyFromJson(json);
}

@freezed
abstract class AppointmentPatient with _$AppointmentPatient {
  const AppointmentPatient._();

  const factory AppointmentPatient({
    required int id,
    required String firstName,
    required String lastName,
    DocumentType? documentType,
    String? documentNumber,
    String? birthDate,
    String? phone,
    String? eps,
  }) = _AppointmentPatient;

  factory AppointmentPatient.fromJson(Map<String, dynamic> json) =>
      _$AppointmentPatientFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Lo que el usuario actual puede hacer con la cita (calculado por el servidor).
@freezed
abstract class AppointmentActions with _$AppointmentActions {
  const factory AppointmentActions({
    @Default(false) bool canCancel,
    @Default(false) bool canReschedule,
    @Default(false) bool canConfirm,
    @Default(false) bool canComplete,
    @Default(false) bool canMarkNoShow,
  }) = _AppointmentActions;

  factory AppointmentActions.fromJson(Map<String, dynamic> json) =>
      _$AppointmentActionsFromJson(json);
}

@freezed
abstract class Appointment with _$Appointment {
  const Appointment._();

  const factory Appointment({
    required int id,
    required AppointmentStatus status,

    /// ISO-8601 con desfase del consultorio, p. ej. `2030-03-04T08:00:00-05:00`.
    required String startAt,
    required String endAt,
    String? reason,
    String? cancellationReason,
    String? cancelledBy,
    int? rescheduledFromId,
    @Default(false) bool hasMedicalRecord,
    required AppointmentDoctor doctor,
    required AppointmentSpecialty specialty,
    required AppointmentPatient patient,
    @Default(AppointmentActions()) AppointmentActions actions,
  }) = _Appointment;

  factory Appointment.fromJson(Map<String, dynamic> json) =>
      _$AppointmentFromJson(json);

  DateTime get start => ClinicTime.wallClock(startAt);
  DateTime get end => ClinicTime.wallClock(endAt);
}

@freezed
abstract class TimeSlot with _$TimeSlot {
  const TimeSlot._();

  const factory TimeSlot({required String startAt, required String endAt}) =
      _TimeSlot;

  factory TimeSlot.fromJson(Map<String, dynamic> json) =>
      _$TimeSlotFromJson(json);

  DateTime get start => ClinicTime.wallClock(startAt);
}

@freezed
abstract class AvailabilityDay with _$AvailabilityDay {
  const AvailabilityDay._();

  const factory AvailabilityDay({
    required String date,
    @Default([]) List<TimeSlot> slots,
  }) = _AvailabilityDay;

  factory AvailabilityDay.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityDayFromJson(json);

  DateTime get day => DateTime.parse(date);
}

@freezed
abstract class MedicalRecord with _$MedicalRecord {
  const factory MedicalRecord({
    required int id,
    required int appointmentId,
    required String doctorName,
    String? chiefComplaint,
    required String diagnosis,
    String? notes,
    String? prescription,
    DateTime? createdAt,
  }) = _MedicalRecord;

  factory MedicalRecord.fromJson(Map<String, dynamic> json) =>
      _$MedicalRecordFromJson(json);
}

@freezed
abstract class DoctorPatient with _$DoctorPatient {
  const DoctorPatient._();

  const factory DoctorPatient({
    required int id,
    required String firstName,
    required String lastName,
    DocumentType? documentType,
    String? documentNumber,
    String? phone,
    @Default(0) int appointments,
    DateTime? lastAppointmentAt,
  }) = _DoctorPatient;

  factory DoctorPatient.fromJson(Map<String, dynamic> json) =>
      _$DoctorPatientFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Datos clínicos al registrar la atención (todos opcionales; diagnóstico obligatorio si hay alguno).
@freezed
abstract class CompleteAppointment with _$CompleteAppointment {
  @JsonSerializable(includeIfNull: false)
  const factory CompleteAppointment({
    String? chiefComplaint,
    String? diagnosis,
    String? notes,
    String? prescription,
  }) = _CompleteAppointment;

  factory CompleteAppointment.fromJson(Map<String, dynamic> json) =>
      _$CompleteAppointmentFromJson(json);
}
