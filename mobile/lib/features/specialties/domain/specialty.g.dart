// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'specialty.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Specialty _$SpecialtyFromJson(Map<String, dynamic> json) => _Specialty(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String?,
  icon: json['icon'] as String?,
  doctorCount: (json['doctorCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SpecialtyToJson(_Specialty instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'icon': instance.icon,
      'doctorCount': instance.doctorCount,
    };

_SpecialtyRef _$SpecialtyRefFromJson(Map<String, dynamic> json) =>
    _SpecialtyRef(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      icon: json['icon'] as String?,
    );

Map<String, dynamic> _$SpecialtyRefToJson(_SpecialtyRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
    };
