import 'dart:async';

import 'package:mediturno/core/errors/app_exception.dart';

import 'fake_admin_repository.dart';

import 'package:mediturno/features/notifications/data/notifications_repository.dart';
import 'package:mediturno/features/notifications/domain/notification_models.dart';
import 'package:mediturno/features/notifications/push/push_service.dart';
import 'package:mediturno/features/appointments/data/appointments_repository.dart';
import 'package:mediturno/features/appointments/domain/appointment_models.dart';
import 'package:mediturno/features/authentication/domain/document_type.dart';
import 'package:mediturno/features/doctors/data/doctors_repository.dart';
import 'package:mediturno/features/doctors/domain/doctor_models.dart';
import 'package:mediturno/features/patients/data/patients_repository.dart';
import 'package:mediturno/features/patients/domain/patient_profile.dart';
import 'package:mediturno/features/profile/data/sessions_repository.dart';
import 'package:mediturno/features/profile/domain/active_session.dart';
import 'package:mediturno/features/specialties/data/specialties_repository.dart';
import 'package:mediturno/features/specialties/domain/specialty.dart';

/// Datos ficticios para pruebas de interfaz (sin red).
const cardiology = Specialty(
  id: 4,
  name: 'Cardiología',
  icon: 'heart',
  doctorCount: 2,
);
const pediatrics = Specialty(
  id: 2,
  name: 'Pediatría',
  icon: 'child',
  doctorCount: 1,
);
const dermatology = Specialty(id: 5, name: 'Dermatología', icon: 'skin');

const drRojas = DoctorSummary(
  id: 10,
  firstName: 'Andrés',
  lastName: 'Rojas',
  specialties: [SpecialtyRef(id: 4, name: 'Cardiología', icon: 'heart')],
);
const drHerrera = DoctorSummary(
  id: 11,
  firstName: 'Camila',
  lastName: 'Herrera',
  specialties: [SpecialtyRef(id: 2, name: 'Pediatría', icon: 'child')],
);

class FakeSpecialtiesRepository implements SpecialtiesRepository {
  @override
  Future<List<Specialty>> fetchAll() async => [
    cardiology,
    dermatology,
    pediatrics,
  ];
}

class FakeDoctorsRepository implements DoctorsRepository {
  final List<({int? specialtyId, String? query, int page})> searches = [];
  final List<WeeklySlot> schedules = [
    const WeeklySlot(
      id: 1,
      dayOfWeek: 1,
      startTime: '08:00',
      endTime: '12:00',
      slotMinutes: 30,
    ),
  ];
  int? deletedScheduleId;

  @override
  Future<PageResult<DoctorSummary>> search({
    int? specialtyId,
    String? query,
    int page = 0,
    int size = 20,
  }) async {
    searches.add((specialtyId: specialtyId, query: query, page: page));
    var items = [drRojas, drHerrera];
    if (specialtyId != null) {
      items = items
          .where((d) => d.specialties.any((s) => s.id == specialtyId))
          .toList();
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      items = items.where((d) => d.fullName.toLowerCase().contains(q)).toList();
    }
    return PageResult(
      content: items,
      page: page,
      totalElements: items.length,
      last: true,
    );
  }

  @override
  Future<DoctorDetail> getById(int id) async => DoctorDetail(
    id: id,
    firstName: 'Andrés',
    lastName: 'Rojas',
    licenseNumber: 'RM-DEV-0002',
    bio: 'Cardiólogo ficticio.',
    specialties: const [
      SpecialtyRef(id: 4, name: 'Cardiología', icon: 'heart'),
    ],
    weeklySchedule: schedules,
  );

  @override
  Future<DoctorProfile> myProfile() async => const DoctorProfile(
    id: 10,
    email: 'andres.rojas@mediturno.dev',
    firstName: 'Andrés',
    lastName: 'Rojas',
    licenseNumber: 'RM-DEV-0002',
    specialties: [SpecialtyRef(id: 4, name: 'Cardiología')],
  );

  @override
  Future<DoctorProfile> updateMyProfile({
    String? bio,
    String? phone,
    required int consultationMinutes,
  }) async => (await myProfile()).copyWith(
    bio: bio,
    phone: phone,
    consultationMinutes: consultationMinutes,
  );

  @override
  Future<List<WeeklySlot>> mySchedules() async => List.of(schedules);

  @override
  Future<WeeklySlot> saveSchedule({
    int? id,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required int slotMinutes,
  }) async {
    final slot = WeeklySlot(
      id: id ?? schedules.length + 100,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      slotMinutes: slotMinutes,
    );
    schedules
      ..removeWhere((s) => s.id == slot.id)
      ..add(slot);
    return slot;
  }

  @override
  Future<void> deleteSchedule(int id) async {
    deletedScheduleId = id;
    schedules.removeWhere((s) => s.id == id);
  }

  @override
  Future<List<AvailabilityException>> myAvailability() async => const [];

  @override
  Future<AvailabilityException> createAvailability({
    required String date,
    required AvailabilityType type,
    String? startTime,
    String? endTime,
    int? slotMinutes,
    String? reason,
  }) async => AvailabilityException(
    id: 1,
    date: date,
    type: type,
    wholeDay: startTime == null,
  );

  @override
  Future<void> deleteAvailability(int id) async {}
}

class FakePatientsRepository implements PatientsRepository {
  PatientProfile profile = const PatientProfile(
    id: 1,
    email: 'paciente1@mediturno.dev',
    firstName: 'Sofía',
    lastName: 'Martínez',
    documentType: DocumentType.cc,
    documentNumber: '1000000001',
  );
  UpdatePatientProfile? lastUpdate;

  @override
  Future<PatientProfile> myProfile() async => profile;

  @override
  Future<PatientProfile> updateMyProfile(UpdatePatientProfile update) async {
    lastUpdate = update;
    profile = profile.copyWith(
      firstName: update.firstName,
      lastName: update.lastName,
      phone: update.phone,
      eps: update.eps,
    );
    return profile;
  }
}

class FakeSessionsRepository implements SessionsRepository {
  final List<ActiveSession> sessions = [
    ActiveSession(
      id: 'a',
      device: 'MediTurno · Android',
      lastActivityAt: DateTime.utc(2026, 11, 20, 15),
      expiresAt: DateTime.utc(2026, 11, 27, 15),
    ),
  ];

  @override
  Future<List<ActiveSession>> list() async => List.of(sessions);

  @override
  Future<void> revoke(String id) async =>
      sessions.removeWhere((s) => s.id == id);
}

/// `yyyy-MM-ddTHH:mm:00-05:00` (hora del consultorio).
String clinicIso(DateTime day, int hour, [int minute = 0]) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}T${hour.toString().padLeft(2, '0')}:'
    '${minute.toString().padLeft(2, '0')}:00-05:00';

Appointment fakeAppointment({
  int id = 500,
  required DateTime day,
  int hour = 9,
  AppointmentStatus status = AppointmentStatus.pending,
  AppointmentActions actions = const AppointmentActions(
    canCancel: true,
    canReschedule: true,
  ),
}) => Appointment(
  id: id,
  status: status,
  startAt: clinicIso(day, hour),
  endAt: clinicIso(day, hour, 30),
  doctor: const AppointmentDoctor(
    id: 10,
    firstName: 'Andrés',
    lastName: 'Rojas',
  ),
  specialty: const AppointmentSpecialty(
    id: 4,
    name: 'Cardiología',
    icon: 'heart',
  ),
  patient: const AppointmentPatient(
    id: 1,
    firstName: 'Sofía',
    lastName: 'Martínez',
    documentType: DocumentType.cc,
    documentNumber: '1000000001',
  ),
  actions: actions,
);

class FakeAppointmentsRepository implements AppointmentsRepository {
  FakeAppointmentsRepository() {
    final today = DateTime.now();
    bookableDay = DateTime(today.year, today.month, today.day + 2);
  }

  late final DateTime bookableDay;
  final List<Appointment> upcoming = [];
  final List<Appointment> history = [];
  final List<String> calls = [];
  AppException? nextError;
  ({int doctorId, int specialtyId, String startAt, String? reason})?
  lastBooking;

  void _maybeThrow() {
    final e = nextError;
    if (e != null) {
      nextError = null;
      throw e;
    }
  }

  Appointment _find(int id) =>
      [...upcoming, ...history].firstWhere((a) => a.id == id);

  void _replace(Appointment a) {
    upcoming.removeWhere((x) => x.id == a.id);
    (a.status.isActive ? upcoming : history).add(a);
  }

  @override
  Future<List<AvailabilityDay>> availability(
    int doctorId, {
    required DateTime from,
    required DateTime to,
  }) async {
    if (bookableDay.isBefore(from) || bookableDay.isAfter(to)) return const [];
    return [
      AvailabilityDay(
        date:
            '${bookableDay.year}-${bookableDay.month.toString().padLeft(2, '0')}-${bookableDay.day.toString().padLeft(2, '0')}',
        slots: [
          TimeSlot(
            startAt: clinicIso(bookableDay, 8),
            endAt: clinicIso(bookableDay, 8, 30),
          ),
          TimeSlot(
            startAt: clinicIso(bookableDay, 14),
            endAt: clinicIso(bookableDay, 14, 30),
          ),
        ],
      ),
    ];
  }

  @override
  Future<Appointment> book({
    required int doctorId,
    required int specialtyId,
    required String startAt,
    String? reason,
  }) async {
    calls.add('book');
    lastBooking = (
      doctorId: doctorId,
      specialtyId: specialtyId,
      startAt: startAt,
      reason: reason,
    );
    _maybeThrow();
    final a = fakeAppointment(
      id: 900,
      day: bookableDay,
      hour: int.parse(startAt.substring(11, 13)),
    );
    upcoming.add(a);
    return a;
  }

  @override
  Future<Appointment> reschedule(int id, String startAt) async {
    calls.add('reschedule:$id');
    _maybeThrow();
    _replace(_find(id).copyWith(status: AppointmentStatus.cancelled));
    final a = fakeAppointment(
      id: 901,
      day: bookableDay,
      hour: int.parse(startAt.substring(11, 13)),
    );
    upcoming.add(a);
    return a;
  }

  @override
  Future<PageResult<Appointment>> mine({
    required bool upcoming,
    int page = 0,
    int size = 50,
  }) async {
    final list = upcoming ? this.upcoming : history;
    return PageResult(
      content: List.of(list),
      page: 0,
      totalElements: list.length,
      last: true,
    );
  }

  @override
  Future<Appointment> get(int id) async => _find(id);

  @override
  Future<MedicalRecord> medicalRecord(int appointmentId) async => MedicalRecord(
    id: 1,
    appointmentId: appointmentId,
    doctorName: 'Andrés Rojas',
    diagnosis: 'Diagnóstico ficticio',
  );

  @override
  Future<Appointment> cancel(int id, {String? reason}) async {
    calls.add('cancel:$id');
    _maybeThrow();
    final a = _find(id).copyWith(
      status: AppointmentStatus.cancelled,
      cancelledBy: 'PATIENT',
      actions: const AppointmentActions(),
    );
    _replace(a);
    return a;
  }

  @override
  Future<Appointment> confirm(int id) async {
    calls.add('confirm:$id');
    final a = _find(id).copyWith(
      status: AppointmentStatus.confirmed,
      actions: const AppointmentActions(canCancel: true),
    );
    _replace(a);
    return a;
  }

  @override
  Future<Appointment> complete(int id, CompleteAppointment data) async {
    calls.add('complete:$id:${data.diagnosis}');
    final a = _find(id).copyWith(
      status: AppointmentStatus.completed,
      hasMedicalRecord: data.diagnosis != null,
    );
    _replace(a);
    return a;
  }

  @override
  Future<Appointment> markNoShow(int id) async {
    calls.add('noShow:$id');
    final a = _find(id).copyWith(status: AppointmentStatus.noShow);
    _replace(a);
    return a;
  }

  @override
  Future<List<Appointment>> doctorAgenda({
    required DateTime from,
    required DateTime to,
  }) async => [...upcoming, ...history]
      .where(
        (a) =>
            !a.start.isBefore(from) &&
            a.start.isBefore(to.add(const Duration(days: 1))),
      )
      .toList();

  @override
  Future<List<DoctorPatient>> doctorPatients() async => const [
    DoctorPatient(
      id: 1,
      firstName: 'Sofía',
      lastName: 'Martínez',
      appointments: 2,
    ),
  ];
}

class FakeNotificationsRepository implements NotificationsRepository {
  final List<AppNotification> items = [];
  NotificationSettings settingsValue = const NotificationSettings();
  final List<String> registered = [];
  final List<String> unregistered = [];

  @override
  Future<PageResult<AppNotification>> list({
    int page = 0,
    int size = 30,
  }) async => PageResult(
    content: List.of(items),
    page: 0,
    totalElements: items.length,
    last: true,
  );

  @override
  Future<int> unreadCount() async => items.where((n) => !n.read).length;

  @override
  Future<void> markRead(int id) async {
    final i = items.indexWhere((n) => n.id == id);
    if (i >= 0) items[i] = items[i].copyWith(read: true);
  }

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < items.length; i++) {
      items[i] = items[i].copyWith(read: true);
    }
  }

  @override
  Future<NotificationSettings> settings() async => settingsValue;

  @override
  Future<NotificationSettings> updateSettings(NotificationSettings s) async =>
      settingsValue = s;

  @override
  Future<void> registerDevice(String token, String platform) async =>
      registered.add(token);

  @override
  Future<void> unregisterDevice(String token, String platform) async =>
      unregistered.add(token);
}

/// Push controlable desde la prueba (simula llegadas y toques en notificaciones).
class FakePushService implements PushService {
  FakePushService({this.token});

  final String? token;
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();

  @override
  Future<String?> obtainToken() async => token;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushMessage> get foregroundMessages => foreground.stream;

  @override
  Stream<PushMessage> get openedMessages => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => null;

  @override
  String get platform => 'ANDROID';
}

/// Conjunto de fakes inyectado por [launchApp].
class FakeBackend {
  final notifications = FakeNotificationsRepository();
  FakePushService push = FakePushService();
  final specialties = FakeSpecialtiesRepository();
  final doctors = FakeDoctorsRepository();
  final patients = FakePatientsRepository();
  final sessions = FakeSessionsRepository();
  final appointments = FakeAppointmentsRepository();
  final admin = FakeAdminRepository();
}
