// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DoctorSummary _$DoctorSummaryFromJson(Map<String, dynamic> json) =>
    _DoctorSummary(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      photoUrl: json['photoUrl'] as String?,
      consultationMinutes: (json['consultationMinutes'] as num?)?.toInt() ?? 30,
      specialties:
          (json['specialties'] as List<dynamic>?)
              ?.map((e) => SpecialtyRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DoctorSummaryToJson(_DoctorSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'photoUrl': instance.photoUrl,
      'consultationMinutes': instance.consultationMinutes,
      'specialties': instance.specialties,
    };

_WeeklySlot _$WeeklySlotFromJson(Map<String, dynamic> json) => _WeeklySlot(
  id: (json['id'] as num).toInt(),
  dayOfWeek: (json['dayOfWeek'] as num).toInt(),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  slotMinutes: (json['slotMinutes'] as num).toInt(),
  validFrom: json['validFrom'] as String?,
  validTo: json['validTo'] as String?,
);

Map<String, dynamic> _$WeeklySlotToJson(_WeeklySlot instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dayOfWeek': instance.dayOfWeek,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'slotMinutes': instance.slotMinutes,
      'validFrom': instance.validFrom,
      'validTo': instance.validTo,
    };

_DoctorDetail _$DoctorDetailFromJson(Map<String, dynamic> json) =>
    _DoctorDetail(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      licenseNumber: json['licenseNumber'] as String,
      bio: json['bio'] as String?,
      photoUrl: json['photoUrl'] as String?,
      consultationMinutes: (json['consultationMinutes'] as num?)?.toInt() ?? 30,
      specialties:
          (json['specialties'] as List<dynamic>?)
              ?.map((e) => SpecialtyRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      weeklySchedule:
          (json['weeklySchedule'] as List<dynamic>?)
              ?.map((e) => WeeklySlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DoctorDetailToJson(_DoctorDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'licenseNumber': instance.licenseNumber,
      'bio': instance.bio,
      'photoUrl': instance.photoUrl,
      'consultationMinutes': instance.consultationMinutes,
      'specialties': instance.specialties,
      'weeklySchedule': instance.weeklySchedule,
    };

_DoctorProfile _$DoctorProfileFromJson(Map<String, dynamic> json) =>
    _DoctorProfile(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      licenseNumber: json['licenseNumber'] as String,
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photoUrl'] as String?,
      consultationMinutes: (json['consultationMinutes'] as num?)?.toInt() ?? 30,
      specialties:
          (json['specialties'] as List<dynamic>?)
              ?.map((e) => SpecialtyRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DoctorProfileToJson(_DoctorProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'licenseNumber': instance.licenseNumber,
      'bio': instance.bio,
      'phone': instance.phone,
      'photoUrl': instance.photoUrl,
      'consultationMinutes': instance.consultationMinutes,
      'specialties': instance.specialties,
    };

_AvailabilityException _$AvailabilityExceptionFromJson(
  Map<String, dynamic> json,
) => _AvailabilityException(
  id: (json['id'] as num).toInt(),
  date: json['date'] as String,
  startTime: json['startTime'] as String?,
  endTime: json['endTime'] as String?,
  type: $enumDecode(_$AvailabilityTypeEnumMap, json['type']),
  slotMinutes: (json['slotMinutes'] as num?)?.toInt(),
  reason: json['reason'] as String?,
  wholeDay: json['wholeDay'] as bool? ?? false,
);

Map<String, dynamic> _$AvailabilityExceptionToJson(
  _AvailabilityException instance,
) => <String, dynamic>{
  'id': instance.id,
  'date': instance.date,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'type': _$AvailabilityTypeEnumMap[instance.type]!,
  'slotMinutes': instance.slotMinutes,
  'reason': instance.reason,
  'wholeDay': instance.wholeDay,
};

const _$AvailabilityTypeEnumMap = {
  AvailabilityType.blocked: 'BLOCKED',
  AvailabilityType.extra: 'EXTRA',
};
