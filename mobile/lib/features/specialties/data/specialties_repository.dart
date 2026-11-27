import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/specialty.dart';

class SpecialtiesRepository {
  SpecialtiesRepository(this._dio);

  final Dio _dio;

  Future<List<Specialty>> fetchAll() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/specialties');
    return response.data!
        .map((e) => Specialty.fromJson(e as Map<String, dynamic>))
        .toList();
  });
}

final specialtiesRepositoryProvider = Provider<SpecialtiesRepository>(
  (ref) => SpecialtiesRepository(ref.watch(dioProvider)),
);

/// Catálogo de especialidades (cambia poco: se mantiene en memoria mientras haya oyentes).
final specialtiesProvider = FutureProvider<List<Specialty>>(
  (ref) => ref.watch(specialtiesRepositoryProvider).fetchAll(),
);

/// Especialidades con médicos disponibles, de mayor a menor oferta.
final popularSpecialtiesProvider = FutureProvider<List<Specialty>>((ref) async {
  final all = await ref.watch(specialtiesProvider.future);
  final withDoctors = all.where((s) => s.doctorCount > 0).toList()
    ..sort((a, b) => b.doctorCount.compareTo(a.doctorCount));
  return withDoctors.take(6).toList();
});
