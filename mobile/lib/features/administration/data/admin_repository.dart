import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../appointments/domain/appointment_models.dart';
import '../../doctors/domain/doctor_models.dart' show PageResult;
import '../domain/admin_models.dart';

/// Endpoints de `/api/v1/admin/**` (solo rol ADMIN; el servidor lo vuelve a validar).
class AdminRepository {
  AdminRepository(this._dio);

  final Dio _dio;

  Future<AdminDashboard> dashboard() => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/admin/dashboard');
    return AdminDashboard.fromJson(response.data!);
  });

  // ------------------------------------------------------------------ usuarios

  Future<PageResult<AdminUser>> users({
    String? query,
    AdminRole? role,
    int page = 0,
    int size = 30,
  }) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/admin/users',
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (role != null) 'role': role.code,
        'page': page,
        'size': size,
      },
    );
    return PageResult.fromJson(response.data!, AdminUser.fromJson);
  });

  Future<AdminUser> setUserEnabled(int id, {required bool enabled}) =>
      _user(_dio.patch('/admin/users/$id/status', data: {'enabled': enabled}));

  Future<AdminUser> unlockUser(int id) =>
      _user(_dio.patch('/admin/users/$id/unlock'));

  Future<AdminUser> setUserRoles(int id, Set<AdminRole> roles) => _user(
    _dio.put(
      '/admin/users/$id/roles',
      data: {'roles': roles.map((r) => r.code).toList()},
    ),
  );

  Future<AdminUser> _user(Future<Response<dynamic>> request) =>
      apiCall(() async {
        final response = await request;
        return AdminUser.fromJson(response.data as Map<String, dynamic>);
      });

  // ------------------------------------------------------------------ médicos

  Future<PageResult<AdminDoctor>> doctors({String? query, int page = 0}) =>
      apiCall(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/admin/doctors',
          queryParameters: {
            if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
            'page': page,
            'size': 50,
          },
        );
        return PageResult.fromJson(response.data!, AdminDoctor.fromJson);
      });

  Future<AdminDoctor> doctor(int id) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/admin/doctors/$id');
    return AdminDoctor.fromJson(response.data!);
  });

  Future<AdminDoctor> saveDoctor(DoctorForm form, {int? id}) => apiCall(
    () async {
      final data = form.toJson(creating: id == null);
      final response = id == null
          ? await _dio.post<Map<String, dynamic>>('/admin/doctors', data: data)
          : await _dio.put<Map<String, dynamic>>(
              '/admin/doctors/$id',
              data: data,
            );
      return AdminDoctor.fromJson(response.data!);
    },
  );

  // ------------------------------------------------------------------ pacientes

  Future<PageResult<AdminPatient>> patients({String? query, int page = 0}) =>
      apiCall(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/admin/patients',
          queryParameters: {
            if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
            'page': page,
            'size': 50,
          },
        );
        return PageResult.fromJson(response.data!, AdminPatient.fromJson);
      });

  Future<AdminPatient> patient(int id) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/admin/patients/$id',
    );
    return AdminPatient.fromJson(response.data!);
  });

  Future<AdminPatient> savePatient(PatientForm form, {int? id}) => apiCall(
    () async {
      final data = form.toJson(creating: id == null);
      final response = id == null
          ? await _dio.post<Map<String, dynamic>>('/admin/patients', data: data)
          : await _dio.put<Map<String, dynamic>>(
              '/admin/patients/$id',
              data: data,
            );
      return AdminPatient.fromJson(response.data!);
    },
  );

  // ------------------------------------------------------------------ especialidades

  Future<List<AdminSpecialty>> specialties() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>('/admin/specialties');
    return response.data!
        .map((e) => AdminSpecialty.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  Future<AdminSpecialty> saveSpecialty({
    int? id,
    required String name,
    String? description,
    String? icon,
    required bool active,
  }) => apiCall(() async {
    final data = {
      'name': name,
      'description': description ?? '',
      'icon': icon ?? '',
      'active': active,
    };
    final response = id == null
        ? await _dio.post<Map<String, dynamic>>(
            '/admin/specialties',
            data: data,
          )
        : await _dio.put<Map<String, dynamic>>(
            '/admin/specialties/$id',
            data: data,
          );
    return AdminSpecialty.fromJson(response.data!);
  });

  // ------------------------------------------------------------------ citas

  Future<PageResult<Appointment>> appointments({
    AppointmentStatus? status,
    DateTime? from,
    DateTime? to,
    String? query,
    int page = 0,
  }) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/admin/appointments',
      queryParameters: {
        if (status != null) 'status': appointmentStatusCode(status),
        if (from != null) 'from': Formatters.isoDate(from),
        if (to != null) 'to': Formatters.isoDate(to),
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        'page': page,
        'size': 50,
      },
    );
    return PageResult.fromJson(response.data!, Appointment.fromJson);
  });

  // ------------------------------------------------------------------ avisos

  /// Devuelve cuántas personas recibirán el aviso.
  Future<int> broadcast({
    required String title,
    required String body,
    required BroadcastAudience audience,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/admin/notifications',
      data: {'title': title, 'body': body, 'audience': audience.code},
    );
    return response.data!['recipients'] as int;
  });
}

/// Código del backend para cada estado (coincide con los `@JsonValue`).
String appointmentStatusCode(AppointmentStatus s) => switch (s) {
  AppointmentStatus.pending => 'PENDING',
  AppointmentStatus.confirmed => 'CONFIRMED',
  AppointmentStatus.cancelled => 'CANCELLED',
  AppointmentStatus.completed => 'COMPLETED',
  AppointmentStatus.noShow => 'NO_SHOW',
};

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(dioProvider)),
);

final adminDashboardProvider = FutureProvider.autoDispose<AdminDashboard>(
  (ref) => ref.watch(adminRepositoryProvider).dashboard(),
);

final adminDoctorProvider = FutureProvider.autoDispose.family<AdminDoctor, int>(
  (ref, id) => ref.watch(adminRepositoryProvider).doctor(id),
);

final adminPatientProvider = FutureProvider.autoDispose
    .family<AdminPatient, int>(
      (ref, id) => ref.watch(adminRepositoryProvider).patient(id),
    );

final adminSpecialtiesProvider =
    FutureProvider.autoDispose<List<AdminSpecialty>>(
      (ref) => ref.watch(adminRepositoryProvider).specialties(),
    );

/// Versión de los listados paginados: al cambiar, cada `PagedListView` se reinicia (su `key`
/// la incluye) y vuelve a pedir la primera página.
class AdminListsVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final adminListsVersionProvider = NotifierProvider<AdminListsVersion, int>(
  AdminListsVersion.new,
);

/// Tras cualquier cambio administrativo se refrescan listados e indicadores.
void invalidateAdmin(WidgetRef ref) => ref
  ..read(adminListsVersionProvider.notifier).bump()
  ..invalidate(adminDashboardProvider)
  ..invalidate(adminDoctorProvider)
  ..invalidate(adminPatientProvider)
  ..invalidate(adminSpecialtiesProvider);
