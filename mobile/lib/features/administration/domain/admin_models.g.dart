// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminDashboard _$AdminDashboardFromJson(Map<String, dynamic> json) =>
    _AdminDashboard(
      totals: DashboardTotals.fromJson(json['totals'] as Map<String, dynamic>),
      appointmentsToday: (json['appointmentsToday'] as num).toInt(),
      appointmentsByStatus:
          (json['appointmentsByStatus'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const {},
      monthly:
          (json['monthly'] as List<dynamic>?)
              ?.map((e) => MonthlyStat.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      topSpecialties:
          (json['topSpecialties'] as List<dynamic>?)
              ?.map((e) => SpecialtyStat.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AdminDashboardToJson(_AdminDashboard instance) =>
    <String, dynamic>{
      'totals': instance.totals,
      'appointmentsToday': instance.appointmentsToday,
      'appointmentsByStatus': instance.appointmentsByStatus,
      'monthly': instance.monthly,
      'topSpecialties': instance.topSpecialties,
    };

_DashboardTotals _$DashboardTotalsFromJson(Map<String, dynamic> json) =>
    _DashboardTotals(
      patients: (json['patients'] as num).toInt(),
      doctors: (json['doctors'] as num).toInt(),
      specialties: (json['specialties'] as num).toInt(),
      appointments: (json['appointments'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardTotalsToJson(_DashboardTotals instance) =>
    <String, dynamic>{
      'patients': instance.patients,
      'doctors': instance.doctors,
      'specialties': instance.specialties,
      'appointments': instance.appointments,
    };

_MonthlyStat _$MonthlyStatFromJson(Map<String, dynamic> json) => _MonthlyStat(
  month: json['month'] as String,
  label: json['label'] as String,
  total: (json['total'] as num).toInt(),
  completed: (json['completed'] as num).toInt(),
  cancelled: (json['cancelled'] as num).toInt(),
);

Map<String, dynamic> _$MonthlyStatToJson(_MonthlyStat instance) =>
    <String, dynamic>{
      'month': instance.month,
      'label': instance.label,
      'total': instance.total,
      'completed': instance.completed,
      'cancelled': instance.cancelled,
    };

_SpecialtyStat _$SpecialtyStatFromJson(Map<String, dynamic> json) =>
    _SpecialtyStat(
      name: json['name'] as String,
      appointments: (json['appointments'] as num).toInt(),
    );

Map<String, dynamic> _$SpecialtyStatToJson(_SpecialtyStat instance) =>
    <String, dynamic>{
      'name': instance.name,
      'appointments': instance.appointments,
    };

_AdminUser _$AdminUserFromJson(Map<String, dynamic> json) => _AdminUser(
  id: (json['id'] as num).toInt(),
  email: json['email'] as String,
  displayName: json['displayName'] as String?,
  roles:
      (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  enabled: json['enabled'] as bool,
  temporarilyLocked: json['temporarilyLocked'] as bool,
  lastLoginAt: json['lastLoginAt'] == null
      ? null
      : DateTime.parse(json['lastLoginAt'] as String),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$AdminUserToJson(_AdminUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'displayName': instance.displayName,
      'roles': instance.roles,
      'enabled': instance.enabled,
      'temporarilyLocked': instance.temporarilyLocked,
      'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
    };

_AdminDoctor _$AdminDoctorFromJson(Map<String, dynamic> json) => _AdminDoctor(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  email: json['email'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  licenseNumber: json['licenseNumber'] as String,
  phone: json['phone'] as String?,
  bio: json['bio'] as String?,
  consultationMinutes: (json['consultationMinutes'] as num?)?.toInt() ?? 30,
  active: json['active'] as bool,
  specialties:
      (json['specialties'] as List<dynamic>?)
          ?.map((e) => SpecialtyRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$AdminDoctorToJson(_AdminDoctor instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'licenseNumber': instance.licenseNumber,
      'phone': instance.phone,
      'bio': instance.bio,
      'consultationMinutes': instance.consultationMinutes,
      'active': instance.active,
      'specialties': instance.specialties,
    };

_AdminPatient _$AdminPatientFromJson(Map<String, dynamic> json) =>
    _AdminPatient(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      documentType: $enumDecode(_$DocumentTypeEnumMap, json['documentType']),
      documentNumber: json['documentNumber'] as String,
      birthDate: json['birthDate'] as String?,
      phone: json['phone'] as String?,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      eps: json['eps'] as String?,
      enabled: json['enabled'] as bool,
    );

Map<String, dynamic> _$AdminPatientToJson(_AdminPatient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'documentType': _$DocumentTypeEnumMap[instance.documentType]!,
      'documentNumber': instance.documentNumber,
      'birthDate': instance.birthDate,
      'phone': instance.phone,
      'gender': _$GenderEnumMap[instance.gender],
      'eps': instance.eps,
      'enabled': instance.enabled,
    };

const _$DocumentTypeEnumMap = {
  DocumentType.cc: 'CC',
  DocumentType.ce: 'CE',
  DocumentType.ti: 'TI',
  DocumentType.rc: 'RC',
  DocumentType.pa: 'PA',
  DocumentType.ppt: 'PPT',
};

const _$GenderEnumMap = {
  Gender.female: 'FEMALE',
  Gender.male: 'MALE',
  Gender.other: 'OTHER',
  Gender.undisclosed: 'UNDISCLOSED',
};

_AdminSpecialty _$AdminSpecialtyFromJson(Map<String, dynamic> json) =>
    _AdminSpecialty(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      active: json['active'] as bool,
      doctorCount: (json['doctorCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AdminSpecialtyToJson(_AdminSpecialty instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'icon': instance.icon,
      'active': instance.active,
      'doctorCount': instance.doctorCount,
    };
