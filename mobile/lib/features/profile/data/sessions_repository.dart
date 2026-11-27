import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/active_session.dart';

class SessionsRepository {
  SessionsRepository(this._dio);

  final Dio _dio;

  Future<List<ActiveSession>> list() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/auth/sessions');
    return response.data!
        .map((e) => ActiveSession.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<void> revoke(String id) =>
      apiCall(() => _dio.delete<void>('/auth/sessions/$id'));
}

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => SessionsRepository(ref.watch(dioProvider)),
);

final activeSessionsProvider = FutureProvider.autoDispose<List<ActiveSession>>(
  (ref) => ref.watch(sessionsRepositoryProvider).list(),
);
