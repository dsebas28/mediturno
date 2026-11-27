// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PatientProfile _$PatientProfileFromJson(Map<String, dynamic> json) =>
    _PatientProfile(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      documentType: $enumDecode(_$DocumentTypeEnumMap, json['documentType']),
      documentNumber: json['documentNumber'] as String,
      birthDate: json['birthDate'] as String?,
      phone: json['phone'] as String?,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      eps: json['eps'] as String?,
      emergencyContactName: json['emergencyContactName'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
    );

Map<String, dynamic> _$PatientProfileToJson(_PatientProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'documentType': _$DocumentTypeEnumMap[instance.documentType]!,
      'documentNumber': instance.documentNumber,
      'birthDate': ?instance.birthDate,
      'phone': ?instance.phone,
      'gender': ?_$GenderEnumMap[instance.gender],
      'eps': ?instance.eps,
      'emergencyContactName': ?instance.emergencyContactName,
      'emergencyContactPhone': ?instance.emergencyContactPhone,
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

_UpdatePatientProfile _$UpdatePatientProfileFromJson(
  Map<String, dynamic> json,
) => _UpdatePatientProfile(
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  phone: json['phone'] as String?,
  birthDate: json['birthDate'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  eps: json['eps'] as String?,
  emergencyContactName: json['emergencyContactName'] as String?,
  emergencyContactPhone: json['emergencyContactPhone'] as String?,
);

Map<String, dynamic> _$UpdatePatientProfileToJson(
  _UpdatePatientProfile instance,
) => <String, dynamic>{
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'phone': ?instance.phone,
  'birthDate': ?instance.birthDate,
  'gender': ?_$GenderEnumMap[instance.gender],
  'eps': ?instance.eps,
  'emergencyContactName': ?instance.emergencyContactName,
  'emergencyContactPhone': ?instance.emergencyContactPhone,
};
