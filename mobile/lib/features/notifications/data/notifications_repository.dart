import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../../doctors/domain/doctor_models.dart' show PageResult;
import '../domain/notification_models.dart';

class NotificationsRepository {
  NotificationsRepository(this._dio);

  final Dio _dio;

  Future<PageResult<AppNotification>> list({int page = 0, int size = 30}) =>
      apiCall(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/notifications',
          queryParameters: {'page': page, 'size': size},
        );
        return PageResult.fromJson(response.data!, AppNotification.fromJson);
      });

  Future<int> unreadCount() => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notifications/unread-count',
    );
    return response.data!['unread'] as int;
  });

  Future<void> markRead(int id) =>
      apiCall(() => _dio.patch<void>('/notifications/$id/read'));

  Future<void> markAllRead() =>
      apiCall(() => _dio.patch<void>('/notifications/read-all'));

  Future<NotificationSettings> settings() => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notifications/preferences',
    );
    return NotificationSettings.fromJson(response.data!);
  });

  Future<NotificationSettings> updateSettings(NotificationSettings s) =>
      apiCall(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          '/notifications/preferences',
          data: {
            'appointmentReminders': s.appointmentReminders,
            'appointmentUpdates': s.appointmentUpdates,
            'adminMessages': s.adminMessages,
            'pushEnabled': s.pushEnabled,
          },
        );
        return NotificationSettings.fromJson(response.data!);
      });

  Future<void> registerDevice(String token, String platform) => apiCall(
    () => _dio.post<void>(
      '/notifications/devices',
      data: {'token': token, 'platform': platform},
    ),
  );

  Future<void> unregisterDevice(String token, String platform) => apiCall(
    () => _dio.delete<void>(
      '/notifications/devices',
      data: {'token': token, 'platform': platform},
    ),
  );
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);

final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>(
  (ref) async =>
      (await ref.watch(notificationsRepositoryProvider).list()).content,
);

/// No leídas para el badge. Se refresca sola cada 60 s (funciona aunque no haya push).
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final timer = Timer(const Duration(seconds: 60), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(notificationsRepositoryProvider).unreadCount();
});

final notificationSettingsProvider =
    FutureProvider.autoDispose<NotificationSettings>(
      (ref) => ref.watch(notificationsRepositoryProvider).settings(),
    );
