import 'package:freezed_annotation/freezed_annotation.dart';

import '../../authentication/domain/document_type.dart';

part 'patient_profile.freezed.dart';
part 'patient_profile.g.dart';

enum Gender {
  @JsonValue('FEMALE')
  female('Femenino'),
  @JsonValue('MALE')
  male('Masculino'),
  @JsonValue('OTHER')
  other('Otro'),
  @JsonValue('UNDISCLOSED')
  undisclosed('Prefiero no decirlo');

  const Gender(this.label);

  final String label;
}

@freezed
abstract class PatientProfile with _$PatientProfile {
  const PatientProfile._();

  @JsonSerializable(includeIfNull: false)
  const factory PatientProfile({
    required int id,
    required String email,
    required String firstName,
    required String lastName,
    required DocumentType documentType,
    required String documentNumber,
    String? birthDate,
    String? phone,
    Gender? gender,
    String? eps,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) = _PatientProfile;

  factory PatientProfile.fromJson(Map<String, dynamic> json) =>
      _$PatientProfileFromJson(json);

  String get fullName => '$firstName $lastName';
}

/// Cuerpo de `PUT /patients/me`.
@freezed
abstract class UpdatePatientProfile with _$UpdatePatientProfile {
  @JsonSerializable(includeIfNull: false)
  const factory UpdatePatientProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? birthDate,
    Gender? gender,
    String? eps,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) = _UpdatePatientProfile;

  factory UpdatePatientProfile.fromJson(Map<String, dynamic> json) =>
      _$UpdatePatientProfileFromJson(json);
}
