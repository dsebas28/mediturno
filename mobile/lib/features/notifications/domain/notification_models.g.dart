// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    _AppNotification(
      id: (json['id'] as num).toInt(),
      type: $enumDecode(
        _$NotificationKindEnumMap,
        json['type'],
        unknownValue: NotificationKind.admin,
      ),
      title: json['title'] as String,
      body: json['body'] as String,
      appointmentId: (json['appointmentId'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      read: json['read'] as bool? ?? false,
    );

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$NotificationKindEnumMap[instance.type]!,
      'title': instance.title,
      'body': instance.body,
      'appointmentId': instance.appointmentId,
      'createdAt': instance.createdAt.toIso8601String(),
      'read': instance.read,
    };

const _$NotificationKindEnumMap = {
  NotificationKind.created: 'APPOINTMENT_CREATED',
  NotificationKind.confirmed: 'APPOINTMENT_CONFIRMED',
  NotificationKind.cancelled: 'APPOINTMENT_CANCELLED',
  NotificationKind.rescheduled: 'APPOINTMENT_RESCHEDULED',
  NotificationKind.reminder: 'APPOINTMENT_REMINDER',
  NotificationKind.admin: 'ADMIN_MESSAGE',
};

_NotificationSettings _$NotificationSettingsFromJson(
  Map<String, dynamic> json,
) => _NotificationSettings(
  appointmentReminders: json['appointmentReminders'] as bool? ?? true,
  appointmentUpdates: json['appointmentUpdates'] as bool? ?? true,
  adminMessages: json['adminMessages'] as bool? ?? true,
  pushEnabled: json['pushEnabled'] as bool? ?? true,
  pushAvailable: json['pushAvailable'] as bool? ?? false,
);

Map<String, dynamic> _$NotificationSettingsToJson(
  _NotificationSettings instance,
) => <String, dynamic>{
  'appointmentReminders': instance.appointmentReminders,
  'appointmentUpdates': instance.appointmentUpdates,
  'adminMessages': instance.adminMessages,
  'pushEnabled': instance.pushEnabled,
  'pushAvailable': instance.pushAvailable,
};
