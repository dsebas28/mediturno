import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/patient_profile.dart';

class PatientsRepository {
  PatientsRepository(this._dio);

  final Dio _dio;

  Future<PatientProfile> myProfile() => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/patients/me');
    return PatientProfile.fromJson(response.data!);
  });

  Future<PatientProfile> updateMyProfile(UpdatePatientProfile update) =>
      apiCall(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          '/patients/me',
          data: update.toJson(),
        );
        return PatientProfile.fromJson(response.data!);
      });
}

final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => PatientsRepository(ref.watch(dioProvider)),
);

final myPatientProfileProvider = FutureProvider.autoDispose<PatientProfile>(
  (ref) => ref.watch(patientsRepositoryProvider).myProfile(),
);
