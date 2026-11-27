// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActiveSession _$ActiveSessionFromJson(Map<String, dynamic> json) =>
    _ActiveSession(
      id: json['id'] as String,
      device: json['device'] as String?,
      ipAddress: json['ipAddress'] as String?,
      lastActivityAt: DateTime.parse(json['lastActivityAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$ActiveSessionToJson(_ActiveSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'device': instance.device,
      'ipAddress': instance.ipAddress,
      'lastActivityAt': instance.lastActivityAt.toIso8601String(),
      'expiresAt': instance.expiresAt.toIso8601String(),
    };
