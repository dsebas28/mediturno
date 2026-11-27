import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/doctor_models.dart';

/// Acceso a médicos: buscador y perfil público (paciente) + perfil y agenda propios (médico).
class DoctorsRepository {
  DoctorsRepository(this._dio);

  final Dio _dio;

  // ------------------------------------------------------------- vista del paciente

  Future<PageResult<DoctorSummary>> search({
    int? specialtyId,
    String? query,
    int page = 0,
    int size = 20,
  }) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/doctors',
      queryParameters: {
        'specialtyId': ?specialtyId,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(response.data!, DoctorSummary.fromJson);
  });

  Future<DoctorDetail> getById(int id) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/doctors/$id');
    return DoctorDetail.fromJson(response.data!);
  });

  // ------------------------------------------------------------- vista del médico

  Future<DoctorProfile> myProfile() => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/doctors/me');
    return DoctorProfile.fromJson(response.data!);
  });

  Future<DoctorProfile> updateMyProfile({
    String? bio,
    String? phone,
    required int consultationMinutes,
  }) => apiCall(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/doctors/me',
      data: {
        'bio': bio,
        'phone': phone,
        'consultationMinutes': consultationMinutes,
      },
    );
    return DoctorProfile.fromJson(response.data!);
  });

  Future<List<WeeklySlot>> mySchedules() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/doctors/me/schedules');
    return response.data!
        .map((e) => WeeklySlot.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  /// Crea ([id] nulo) o modifica una franja semanal.
  Future<WeeklySlot> saveSchedule({
    int? id,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required int slotMinutes,
  }) => apiCall(() async {
    final body = {
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'slotMinutes': slotMinutes,
    };
    final response = id == null
        ? await _dio.post<Map<String, dynamic>>(
            '/doctors/me/schedules',
            data: body,
          )
        : await _dio.put<Map<String, dynamic>>(
            '/doctors/me/schedules/$id',
            data: body,
          );
    return WeeklySlot.fromJson(response.data!);
  });

  Future<void> deleteSchedule(int id) =>
      apiCall(() => _dio.delete<void>('/doctors/me/schedules/$id'));

  Future<List<AvailabilityException>> myAvailability() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/doctors/me/availability');
    return response.data!
        .map((e) => AvailabilityException.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<AvailabilityException> createAvailability({
    required String date,
    required AvailabilityType type,
    String? startTime,
    String? endTime,
    int? slotMinutes,
    String? reason,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/doctors/me/availability',
      data: {
        'date': date,
        'type': type == AvailabilityType.blocked ? 'BLOCKED' : 'EXTRA',
        'startTime': ?startTime,
        'endTime': ?endTime,
        'slotMinutes': ?slotMinutes,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    return AvailabilityException.fromJson(response.data!);
  });

  Future<void> deleteAvailability(int id) =>
      apiCall(() => _dio.delete<void>('/doctors/me/availability/$id'));
}

final doctorsRepositoryProvider = Provider<DoctorsRepository>(
  (ref) => DoctorsRepository(ref.watch(dioProvider)),
);

/// Perfil público de un médico.
final doctorDetailProvider = FutureProvider.autoDispose
    .family<DoctorDetail, int>(
      (ref, id) => ref.watch(doctorsRepositoryProvider).getById(id),
    );

/// Médicos destacados para el dashboard del paciente (primera página del buscador).
final featuredDoctorsProvider = FutureProvider.autoDispose<List<DoctorSummary>>(
  (ref) async =>
      (await ref.watch(doctorsRepositoryProvider).search(size: 5)).content,
);

/// Perfil del médico autenticado.
final myDoctorProfileProvider = FutureProvider.autoDispose<DoctorProfile>(
  (ref) => ref.watch(doctorsRepositoryProvider).myProfile(),
);

final mySchedulesProvider = FutureProvider.autoDispose<List<WeeklySlot>>(
  (ref) => ref.watch(doctorsRepositoryProvider).mySchedules(),
);

final myAvailabilityProvider =
    FutureProvider.autoDispose<List<AvailabilityException>>(
      (ref) => ref.watch(doctorsRepositoryProvider).myAvailability(),
    );
