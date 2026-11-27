import 'package:freezed_annotation/freezed_annotation.dart';

import '../../authentication/domain/document_type.dart';
import '../../patients/domain/patient_profile.dart' show Gender;
import '../../specialties/domain/specialty.dart';

part 'admin_models.freezed.dart';
part 'admin_models.g.dart';

// ===================================================================== dashboard

@freezed
abstract class AdminDashboard with _$AdminDashboard {
  const factory AdminDashboard({
    required DashboardTotals totals,
    required int appointmentsToday,
    @Default({}) Map<String, int> appointmentsByStatus,
    @Default([]) List<MonthlyStat> monthly,
    @Default([]) List<SpecialtyStat> topSpecialties,
  }) = _AdminDashboard;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardFromJson(json);
}

@freezed
abstract class DashboardTotals with _$DashboardTotals {
  const factory DashboardTotals({
    required int patients,
    required int doctors,
    required int specialties,
    required int appointments,
  }) = _DashboardTotals;

  factory DashboardTotals.fromJson(Map<String, dynamic> json) =>
      _$DashboardTotalsFromJson(json);
}

/// [month] en formato `yyyy-MM`; [label] es la abreviatura en español ("nov").
@freezed
abstract class MonthlyStat with _$MonthlyStat {
  const factory MonthlyStat({
    required String month,
    required String label,
    required int total,
    required int completed,
    required int cancelled,
  }) = _MonthlyStat;

  factory MonthlyStat.fromJson(Map<String, dynamic> json) =>
      _$MonthlyStatFromJson(json);
}

@freezed
abstract class SpecialtyStat with _$SpecialtyStat {
  const factory SpecialtyStat({
    required String name,
    required int appointments,
  }) = _SpecialtyStat;

  factory SpecialtyStat.fromJson(Map<String, dynamic> json) =>
      _$SpecialtyStatFromJson(json);
}

// ===================================================================== usuarios

enum AdminRole {
  @JsonValue('ROLE_PATIENT')
  patient('ROLE_PATIENT', 'Paciente'),
  @JsonValue('ROLE_DOCTOR')
  doctor('ROLE_DOCTOR', 'Médico'),
  @JsonValue('ROLE_ADMIN')
  admin('ROLE_ADMIN', 'Administrador');

  const AdminRole(this.code, this.label);

  final String code;
  final String label;

  static AdminRole? fromCode(String code) =>
      values.where((r) => r.code == code).firstOrNull;
}

@freezed
abstract class AdminUser with _$AdminUser {
  const AdminUser._();

  const factory AdminUser({
    required int id,
    required String email,
    String? displayName,
    @Default([]) List<String> roles,
    required bool enabled,
    required bool temporarilyLocked,
    DateTime? lastLoginAt,
    DateTime? createdAt,
  }) = _AdminUser;

  factory AdminUser.fromJson(Map<String, dynamic> json) =>
      _$AdminUserFromJson(json);

  Set<AdminRole> get roleSet => roles.map(AdminRole.fromCode).nonNulls.toSet();

  String get title => displayName ?? email;
}

// ===================================================================== médicos

@freezed
abstract class AdminDoctor with _$AdminDoctor {
  const AdminDoctor._();

  const factory AdminDoctor({
    required int id,
    required int userId,
    required String email,
    required String firstName,
    required String lastName,
    required String licenseNumber,
    String? phone,
    String? bio,
    @Default(30) int consultationMinutes,
    required bool active,
    @Default([]) List<SpecialtyRef> specialties,
  }) = _AdminDoctor;

  factory AdminDoctor.fromJson(Map<String, dynamic> json) =>
      _$AdminDoctorFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Datos del formulario de médico. [email] y [password] solo aplican al crear.
class DoctorForm {
  const DoctorForm({
    this.email,
    this.password,
    required this.firstName,
    required this.lastName,
    required this.licenseNumber,
    this.phone,
    this.bio,
    required this.consultationMinutes,
    required this.specialtyIds,
    this.active = true,
  });

  final String? email;
  final String? password;
  final String firstName;
  final String lastName;
  final String licenseNumber;
  final String? phone;
  final String? bio;
  final int consultationMinutes;
  final Set<int> specialtyIds;
  final bool active;

  Map<String, dynamic> toJson({required bool creating}) => {
    if (creating) 'email': email,
    if (creating) 'password': password,
    'firstName': firstName,
    'lastName': lastName,
    'licenseNumber': licenseNumber,
    'phone': phone ?? '',
    'bio': bio ?? '',
    'consultationMinutes': consultationMinutes,
    'specialtyIds': specialtyIds.toList(),
    if (!creating) 'active': active,
  };
}

// ===================================================================== pacientes

@freezed
abstract class AdminPatient with _$AdminPatient {
  const AdminPatient._();

  const factory AdminPatient({
    required int id,
    required int userId,
    required String email,
    required String firstName,
    required String lastName,
    required DocumentType documentType,
    required String documentNumber,
    String? birthDate,
    String? phone,
    Gender? gender,
    String? eps,
    required bool enabled,
  }) = _AdminPatient;

  factory AdminPatient.fromJson(Map<String, dynamic> json) =>
      _$AdminPatientFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Datos del formulario de paciente. [email], [password] y [consentObtained] solo al crear.
class PatientForm {
  const PatientForm({
    this.email,
    this.password,
    required this.firstName,
    required this.lastName,
    required this.documentType,
    required this.documentNumber,
    this.phone,
    this.birthDate,
    this.gender,
    this.eps,
    this.enabled = true,
    this.consentObtained = false,
  });

  final String? email;
  final String? password;
  final String firstName;
  final String lastName;
  final DocumentType documentType;
  final String documentNumber;
  final String? phone;
  final String? birthDate;
  final Gender? gender;
  final String? eps;
  final bool enabled;
  final bool consentObtained;

  static const _genders = {
    Gender.female: 'FEMALE',
    Gender.male: 'MALE',
    Gender.other: 'OTHER',
    Gender.undisclosed: 'UNDISCLOSED',
  };

  Map<String, dynamic> toJson({required bool creating}) => {
    if (creating) 'email': email,
    if (creating) 'password': password,
    if (creating) 'consentObtained': consentObtained,
    'firstName': firstName,
    'lastName': lastName,
    'documentType': documentType.code,
    'documentNumber': documentNumber,
    'phone': phone ?? '',
    if (birthDate != null && birthDate!.isNotEmpty) 'birthDate': birthDate,
    if (!creating && gender != null) 'gender': _genders[gender],
    if (!creating) 'eps': eps ?? '',
    if (!creating) 'enabled': enabled,
  };
}

// ===================================================================== especialidades

@freezed
abstract class AdminSpecialty with _$AdminSpecialty {
  const factory AdminSpecialty({
    required int id,
    required String name,
    String? description,
    String? icon,
    required bool active,
    @Default(0) int doctorCount,
  }) = _AdminSpecialty;

  factory AdminSpecialty.fromJson(Map<String, dynamic> json) =>
      _$AdminSpecialtyFromJson(json);
}

// ===================================================================== avisos

enum BroadcastAudience {
  all('ALL', 'Todos'),
  patients('PATIENTS', 'Pacientes'),
  doctors('DOCTORS', 'Médicos');

  const BroadcastAudience(this.code, this.label);

  final String code;
  final String label;
}
