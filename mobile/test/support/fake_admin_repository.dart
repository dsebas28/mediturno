import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/features/administration/data/admin_repository.dart';
import 'package:mediturno/features/administration/domain/admin_models.dart';
import 'package:mediturno/features/appointments/domain/appointment_models.dart';
import 'package:mediturno/features/authentication/domain/document_type.dart';
import 'package:mediturno/features/doctors/domain/doctor_models.dart'
    show PageResult;
import 'package:mediturno/features/specialties/domain/specialty.dart';

PageResult<T> _page<T>(List<T> items) => PageResult(
  content: items,
  page: 0,
  totalElements: items.length,
  last: true,
);

/// Panel administrativo en memoria (datos ficticios).
class FakeAdminRepository implements AdminRepository {
  AdminDashboard dashboardData = const AdminDashboard(
    totals: DashboardTotals(
      patients: 128,
      doctors: 12,
      specialties: 10,
      appointments: 342,
    ),
    appointmentsToday: 17,
    appointmentsByStatus: {
      'PENDING': 20,
      'CONFIRMED': 35,
      'COMPLETED': 240,
      'CANCELLED': 40,
      'NO_SHOW': 7,
    },
    monthly: [
      MonthlyStat(
        month: '2026-06',
        label: 'jun',
        total: 40,
        completed: 32,
        cancelled: 5,
      ),
      MonthlyStat(
        month: '2026-07',
        label: 'jul',
        total: 52,
        completed: 41,
        cancelled: 6,
      ),
      MonthlyStat(
        month: '2026-08',
        label: 'ago',
        total: 48,
        completed: 40,
        cancelled: 4,
      ),
      MonthlyStat(
        month: '2026-09',
        label: 'sept',
        total: 61,
        completed: 50,
        cancelled: 7,
      ),
      MonthlyStat(
        month: '2026-10',
        label: 'oct',
        total: 70,
        completed: 58,
        cancelled: 9,
      ),
      MonthlyStat(
        month: '2026-11',
        label: 'nov',
        total: 71,
        completed: 19,
        cancelled: 9,
      ),
    ],
    topSpecialties: [
      SpecialtyStat(name: 'Medicina General', appointments: 120),
      SpecialtyStat(name: 'Pediatría', appointments: 64),
      SpecialtyStat(name: 'Cardiología', appointments: 41),
    ],
  );

  final List<AdminUser> userList = [
    const AdminUser(
      id: 1,
      email: 'admin@test.dev',
      displayName: null,
      roles: ['ROLE_ADMIN'],
      enabled: true,
      temporarilyLocked: false,
    ),
    const AdminUser(
      id: 2,
      email: 'sofia@test.dev',
      displayName: 'Sofía Martínez',
      roles: ['ROLE_PATIENT'],
      enabled: true,
      temporarilyLocked: true,
    ),
  ];

  final List<AdminDoctor> doctorList = [
    const AdminDoctor(
      id: 10,
      userId: 3,
      email: 'rojas@test.dev',
      firstName: 'Andrés',
      lastName: 'Rojas',
      licenseNumber: 'RM-1001',
      active: true,
      specialties: [SpecialtyRef(id: 4, name: 'Cardiología', icon: 'heart')],
    ),
  ];

  final List<AdminPatient> patientList = [
    const AdminPatient(
      id: 1,
      userId: 2,
      email: 'sofia@test.dev',
      firstName: 'Sofía',
      lastName: 'Martínez',
      documentType: DocumentType.cc,
      documentNumber: '1000000001',
      enabled: true,
    ),
  ];

  final List<AdminSpecialty> specialtyList = [
    const AdminSpecialty(
      id: 4,
      name: 'Cardiología',
      icon: 'heart',
      active: true,
      doctorCount: 1,
    ),
    const AdminSpecialty(id: 5, name: 'Pediatría', icon: 'child', active: true),
  ];

  final List<Appointment> appointmentList = [];
  final List<Map<String, Object?>> calls = [];

  AdminUser _replaceUser(int id, AdminUser Function(AdminUser) change) {
    final i = userList.indexWhere((u) => u.id == id);
    return userList[i] = change(userList[i]);
  }

  @override
  Future<AdminDashboard> dashboard() async => dashboardData;

  @override
  Future<PageResult<AdminUser>> users({
    String? query,
    AdminRole? role,
    int page = 0,
    int size = 30,
  }) async => _page(
    userList
        .where((u) => query == null || u.email.contains(query))
        .where((u) => role == null || u.roles.contains(role.code))
        .toList(),
  );

  @override
  Future<AdminUser> setUserEnabled(int id, {required bool enabled}) async =>
      _replaceUser(id, (u) => u.copyWith(enabled: enabled));

  @override
  Future<AdminUser> unlockUser(int id) async =>
      _replaceUser(id, (u) => u.copyWith(temporarilyLocked: false));

  @override
  Future<AdminUser> setUserRoles(int id, Set<AdminRole> roles) async =>
      _replaceUser(
        id,
        (u) => u.copyWith(roles: [for (final r in roles) r.code]),
      );

  @override
  Future<PageResult<AdminDoctor>> doctors({
    String? query,
    int page = 0,
  }) async => _page(doctorList);

  @override
  Future<AdminDoctor> doctor(int id) async =>
      doctorList.firstWhere((d) => d.id == id);

  @override
  Future<AdminDoctor> saveDoctor(DoctorForm form, {int? id}) async {
    calls.add({'saveDoctor': id, ...form.toJson(creating: id == null)});
    if (doctorList.any(
      (d) => d.licenseNumber == form.licenseNumber && d.id != id,
    )) {
      throw const ApiException(
        statusCode: 409,
        code: 'DUPLICATE_RESOURCE',
        message: 'Ya existe un médico con ese registro profesional.',
      );
    }
    final saved = AdminDoctor(
      id: id ?? 99,
      userId: 50,
      email: form.email ?? 'x@test.dev',
      firstName: form.firstName,
      lastName: form.lastName,
      licenseNumber: form.licenseNumber,
      consultationMinutes: form.consultationMinutes,
      active: form.active,
      specialties: [
        for (final s in specialtyList.where(
          (s) => form.specialtyIds.contains(s.id),
        ))
          SpecialtyRef(id: s.id, name: s.name, icon: s.icon),
      ],
    );
    doctorList
      ..removeWhere((d) => d.id == saved.id)
      ..add(saved);
    return saved;
  }

  @override
  Future<PageResult<AdminPatient>> patients({
    String? query,
    int page = 0,
  }) async => _page(patientList);

  @override
  Future<AdminPatient> patient(int id) async =>
      patientList.firstWhere((p) => p.id == id);

  @override
  Future<AdminPatient> savePatient(PatientForm form, {int? id}) async {
    calls.add({'savePatient': id, ...form.toJson(creating: id == null)});
    return patientList.first;
  }

  @override
  Future<List<AdminSpecialty>> specialties() async => specialtyList;

  @override
  Future<AdminSpecialty> saveSpecialty({
    int? id,
    required String name,
    String? description,
    String? icon,
    required bool active,
  }) async {
    final saved = AdminSpecialty(
      id: id ?? 77,
      name: name,
      description: description,
      icon: icon,
      active: active,
    );
    specialtyList
      ..removeWhere((s) => s.id == saved.id)
      ..add(saved);
    return saved;
  }

  @override
  Future<PageResult<Appointment>> appointments({
    AppointmentStatus? status,
    DateTime? from,
    DateTime? to,
    String? query,
    int page = 0,
  }) async => _page(
    appointmentList.where((a) => status == null || a.status == status).toList(),
  );

  @override
  Future<int> broadcast({
    required String title,
    required String body,
    required BroadcastAudience audience,
  }) async {
    calls.add({'broadcast': audience.code, 'title': title});
    return 42;
  }
}
