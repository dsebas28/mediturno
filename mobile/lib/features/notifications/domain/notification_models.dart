import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

enum NotificationKind {
  @JsonValue('APPOINTMENT_CREATED')
  created,
  @JsonValue('APPOINTMENT_CONFIRMED')
  confirmed,
  @JsonValue('APPOINTMENT_CANCELLED')
  cancelled,
  @JsonValue('APPOINTMENT_RESCHEDULED')
  rescheduled,
  @JsonValue('APPOINTMENT_REMINDER')
  reminder,
  @JsonValue('ADMIN_MESSAGE')
  admin,
}

@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required int id,
    @JsonKey(unknownEnumValue: NotificationKind.admin)
    required NotificationKind type,
    required String title,
    required String body,
    int? appointmentId,
    required DateTime createdAt,
    @Default(false) bool read,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);
}

@freezed
abstract class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    @Default(true) bool appointmentReminders,
    @Default(true) bool appointmentUpdates,
    @Default(true) bool adminMessages,
    @Default(true) bool pushEnabled,

    /// El servidor tiene Firebase configurado (si no, solo hay centro de notificaciones).
    @Default(false) bool pushAvailable,
  }) = _NotificationSettings;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
}
