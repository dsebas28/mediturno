import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../doctors/domain/doctor_models.dart' show PageResult;
import '../domain/appointment_models.dart';

class AppointmentsRepository {
  AppointmentsRepository(this._dio);

  final Dio _dio;

  // ------------------------------------------------------------- disponibilidad y reserva

  Future<List<AvailabilityDay>> availability(
    int doctorId, {
    required DateTime from,
    required DateTime to,
  }) => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(
      '/doctors/$doctorId/availability',
      queryParameters: {
        'from': Formatters.isoDate(from),
        'to': Formatters.isoDate(to),
      },
    );
    return response.data!
        .map((e) => AvailabilityDay.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<Appointment> book({
    required int doctorId,
    required int specialtyId,
    required String startAt,
    String? reason,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/appointments',
      data: {
        'doctorId': doctorId,
        'specialtyId': specialtyId,
        'startAt': startAt,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    return Appointment.fromJson(response.data!);
  });

  Future<Appointment> reschedule(int id, String startAt) =>
      _patch('/appointments/$id/reschedule', {'startAt': startAt});

  // ------------------------------------------------------------- consulta

  Future<PageResult<Appointment>> mine({
    required bool upcoming,
    int page = 0,
    int size = 50,
  }) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/appointments/my',
      queryParameters: {
        'scope': upcoming ? 'upcoming' : 'history',
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(response.data!, Appointment.fromJson);
  });

  Future<Appointment> get(int id) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/appointments/$id');
    return Appointment.fromJson(response.data!);
  });

  Future<MedicalRecord> medicalRecord(int appointmentId) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/appointments/$appointmentId/medical-record',
    );
    return MedicalRecord.fromJson(response.data!);
  });

  // ------------------------------------------------------------- acciones

  Future<Appointment> cancel(int id, {String? reason}) => _patch(
    '/appointments/$id/cancel',
    {if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim()},
  );

  Future<Appointment> confirm(int id) =>
      _patch('/appointments/$id/confirm', null);

  Future<Appointment> complete(int id, CompleteAppointment data) =>
      _patch('/appointments/$id/complete', data.toJson());

  Future<Appointment> markNoShow(int id) =>
      _patch('/appointments/$id/no-show', null);

  // ------------------------------------------------------------- médico

  Future<List<Appointment>> doctorAgenda({
    required DateTime from,
    required DateTime to,
  }) => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(
      '/doctors/me/appointments',
      queryParameters: {
        'from': Formatters.isoDate(from),
        'to': Formatters.isoDate(to),
      },
    );
    return response.data!
        .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<List<DoctorPatient>> doctorPatients() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/doctors/me/patients');
    return response.data!
        .map((e) => DoctorPatient.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<Appointment> _patch(String path, Map<String, dynamic>? body) =>
      apiCall(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          path,
          data: body,
        );
        return Appointment.fromJson(response.data!);
      });
}

final appointmentsRepositoryProvider = Provider<AppointmentsRepository>(
  (ref) => AppointmentsRepository(ref.watch(dioProvider)),
);

/// Próximas citas del paciente (pendientes y confirmadas), de la más cercana a la más lejana.
final upcomingAppointmentsProvider =
    FutureProvider.autoDispose<List<Appointment>>(
      (ref) async =>
          (await ref.watch(appointmentsRepositoryProvider).mine(upcoming: true))
              .content,
    );

final appointmentHistoryProvider =
    FutureProvider.autoDispose<List<Appointment>>(
      (ref) async =>
          (await ref
                  .watch(appointmentsRepositoryProvider)
                  .mine(upcoming: false))
              .content,
    );

final appointmentDetailProvider = FutureProvider.autoDispose
    .family<Appointment, int>(
      (ref, id) => ref.watch(appointmentsRepositoryProvider).get(id),
    );

final medicalRecordProvider = FutureProvider.autoDispose
    .family<MedicalRecord, int>(
      (ref, id) => ref.watch(appointmentsRepositoryProvider).medicalRecord(id),
    );

/// Rango de fechas (clave de proveedores por rango).
typedef DateRange = ({DateTime from, DateTime to});

final availabilityProvider = FutureProvider.autoDispose
    .family<List<AvailabilityDay>, ({int doctorId, DateRange range})>(
      (ref, key) => ref
          .watch(appointmentsRepositoryProvider)
          .availability(key.doctorId, from: key.range.from, to: key.range.to),
    );

final doctorAgendaProvider = FutureProvider.autoDispose
    .family<List<Appointment>, DateRange>(
      (ref, range) => ref
          .watch(appointmentsRepositoryProvider)
          .doctorAgenda(from: range.from, to: range.to),
    );

final doctorPatientsProvider = FutureProvider.autoDispose<List<DoctorPatient>>(
  (ref) => ref.watch(appointmentsRepositoryProvider).doctorPatients(),
);

/// Refresca todo lo que depende de las citas tras una acción.
void invalidateAppointments(WidgetRef ref) {
  ref
    ..invalidate(upcomingAppointmentsProvider)
    ..invalidate(appointmentHistoryProvider)
    ..invalidate(appointmentDetailProvider)
    ..invalidate(doctorAgendaProvider)
    ..invalidate(doctorPatientsProvider)
    ..invalidate(availabilityProvider);
}
