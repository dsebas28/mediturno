import 'package:freezed_annotation/freezed_annotation.dart';

import '../../specialties/domain/specialty.dart';

part 'doctor_models.freezed.dart';
part 'doctor_models.g.dart';

/// Médico en listados.
@freezed
abstract class DoctorSummary with _$DoctorSummary {
  const DoctorSummary._();

  const factory DoctorSummary({
    required int id,
    required String firstName,
    required String lastName,
    String? photoUrl,
    @Default(30) int consultationMinutes,
    @Default([]) List<SpecialtyRef> specialties,
  }) = _DoctorSummary;

  factory DoctorSummary.fromJson(Map<String, dynamic> json) =>
      _$DoctorSummaryFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Franja semanal. [dayOfWeek]: 1 = lunes … 7 = domingo. Horas en formato `HH:mm`.
@freezed
abstract class WeeklySlot with _$WeeklySlot {
  const factory WeeklySlot({
    required int id,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required int slotMinutes,
    String? validFrom,
    String? validTo,
  }) = _WeeklySlot;

  factory WeeklySlot.fromJson(Map<String, dynamic> json) =>
      _$WeeklySlotFromJson(json);
}

/// Perfil público del médico (lo que ve el paciente).
@freezed
abstract class DoctorDetail with _$DoctorDetail {
  const DoctorDetail._();

  const factory DoctorDetail({
    required int id,
    required String firstName,
    required String lastName,
    required String licenseNumber,
    String? bio,
    String? photoUrl,
    @Default(30) int consultationMinutes,
    @Default([]) List<SpecialtyRef> specialties,
    @Default([]) List<WeeklySlot> weeklySchedule,
  }) = _DoctorDetail;

  factory DoctorDetail.fromJson(Map<String, dynamic> json) =>
      _$DoctorDetailFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Perfil propio del médico autenticado.
@freezed
abstract class DoctorProfile with _$DoctorProfile {
  const DoctorProfile._();

  const factory DoctorProfile({
    required int id,
    required String email,
    required String firstName,
    required String lastName,
    required String licenseNumber,
    String? bio,
    String? phone,
    String? photoUrl,
    @Default(30) int consultationMinutes,
    @Default([]) List<SpecialtyRef> specialties,
  }) = _DoctorProfile;

  factory DoctorProfile.fromJson(Map<String, dynamic> json) =>
      _$DoctorProfileFromJson(json);

  String get fullName => '$firstName $lastName';
}

enum AvailabilityType {
  @JsonValue('BLOCKED')
  blocked,
  @JsonValue('EXTRA')
  extra,
}

/// Excepción de agenda en una fecha (bloqueo o franja extra).
@freezed
abstract class AvailabilityException with _$AvailabilityException {
  const factory AvailabilityException({
    required int id,
    required String date,
    String? startTime,
    String? endTime,
    required AvailabilityType type,
    int? slotMinutes,
    String? reason,
    @Default(false) bool wholeDay,
  }) = _AvailabilityException;

  factory AvailabilityException.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityExceptionFromJson(json);
}

/// Página de resultados del backend (`PageResponse`).
class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.totalElements,
    required this.last,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) item,
  ) => PageResult(
    content: (json['content'] as List<dynamic>)
        .map((e) => item(e as Map<String, dynamic>))
        .toList(),
    page: json['page'] as int,
    totalElements: json['totalElements'] as int,
    last: json['last'] as bool,
  );

  final List<T> content;
  final int page;
  final int totalElements;
  final bool last;
}
