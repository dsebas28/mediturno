// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppointmentDoctor _$AppointmentDoctorFromJson(Map<String, dynamic> json) =>
    _AppointmentDoctor(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
    );

Map<String, dynamic> _$AppointmentDoctorToJson(_AppointmentDoctor instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
    };

_AppointmentSpecialty _$AppointmentSpecialtyFromJson(
  Map<String, dynamic> json,
) => _AppointmentSpecialty(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  icon: json['icon'] as String?,
);

Map<String, dynamic> _$AppointmentSpecialtyToJson(
  _AppointmentSpecialty instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'icon': instance.icon,
};

_AppointmentPatient _$AppointmentPatientFromJson(Map<String, dynamic> json) =>
    _AppointmentPatient(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      documentType: $enumDecodeNullable(
        _$DocumentTypeEnumMap,
        json['documentType'],
      ),
      documentNumber: json['documentNumber'] as String?,
      birthDate: json['birthDate'] as String?,
      phone: json['phone'] as String?,
      eps: json['eps'] as String?,
    );

Map<String, dynamic> _$AppointmentPatientToJson(_AppointmentPatient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'documentType': _$DocumentTypeEnumMap[instance.documentType],
      'documentNumber': instance.documentNumber,
      'birthDate': instance.birthDate,
      'phone': instance.phone,
      'eps': instance.eps,
    };

const _$DocumentTypeEnumMap = {
  DocumentType.cc: 'CC',
  DocumentType.ce: 'CE',
  DocumentType.ti: 'TI',
  DocumentType.rc: 'RC',
  DocumentType.pa: 'PA',
  DocumentType.ppt: 'PPT',
};

_AppointmentActions _$AppointmentActionsFromJson(Map<String, dynamic> json) =>
    _AppointmentActions(
      canCancel: json['canCancel'] as bool? ?? false,
      canReschedule: json['canReschedule'] as bool? ?? false,
      canConfirm: json['canConfirm'] as bool? ?? false,
      canComplete: json['canComplete'] as bool? ?? false,
      canMarkNoShow: json['canMarkNoShow'] as bool? ?? false,
    );

Map<String, dynamic> _$AppointmentActionsToJson(_AppointmentActions instance) =>
    <String, dynamic>{
      'canCancel': instance.canCancel,
      'canReschedule': instance.canReschedule,
      'canConfirm': instance.canConfirm,
      'canComplete': instance.canComplete,
      'canMarkNoShow': instance.canMarkNoShow,
    };

_Appointment _$AppointmentFromJson(Map<String, dynamic> json) => _Appointment(
  id: (json['id'] as num).toInt(),
  status: $enumDecode(_$AppointmentStatusEnumMap, json['status']),
  startAt: json['startAt'] as String,
  endAt: json['endAt'] as String,
  reason: json['reason'] as String?,
  cancellationReason: json['cancellationReason'] as String?,
  cancelledBy: json['cancelledBy'] as String?,
  rescheduledFromId: (json['rescheduledFromId'] as num?)?.toInt(),
  hasMedicalRecord: json['hasMedicalRecord'] as bool? ?? false,
  doctor: AppointmentDoctor.fromJson(json['doctor'] as Map<String, dynamic>),
  specialty: AppointmentSpecialty.fromJson(
    json['specialty'] as Map<String, dynamic>,
  ),
  patient: AppointmentPatient.fromJson(json['patient'] as Map<String, dynamic>),
  actions: json['actions'] == null
      ? const AppointmentActions()
      : AppointmentActions.fromJson(json['actions'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AppointmentToJson(_Appointment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$AppointmentStatusEnumMap[instance.status]!,
      'startAt': instance.startAt,
      'endAt': instance.endAt,
      'reason': instance.reason,
      'cancellationReason': instance.cancellationReason,
      'cancelledBy': instance.cancelledBy,
      'rescheduledFromId': instance.rescheduledFromId,
      'hasMedicalRecord': instance.hasMedicalRecord,
      'doctor': instance.doctor,
      'specialty': instance.specialty,
      'patient': instance.patient,
      'actions': instance.actions,
    };

const _$AppointmentStatusEnumMap = {
  AppointmentStatus.pending: 'PENDING',
  AppointmentStatus.confirmed: 'CONFIRMED',
  AppointmentStatus.cancelled: 'CANCELLED',
  AppointmentStatus.completed: 'COMPLETED',
  AppointmentStatus.noShow: 'NO_SHOW',
};

_TimeSlot _$TimeSlotFromJson(Map<String, dynamic> json) => _TimeSlot(
  startAt: json['startAt'] as String,
  endAt: json['endAt'] as String,
);

Map<String, dynamic> _$TimeSlotToJson(_TimeSlot instance) => <String, dynamic>{
  'startAt': instance.startAt,
  'endAt': instance.endAt,
};

_AvailabilityDay _$AvailabilityDayFromJson(Map<String, dynamic> json) =>
    _AvailabilityDay(
      date: json['date'] as String,
      slots:
          (json['slots'] as List<dynamic>?)
              ?.map((e) => TimeSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AvailabilityDayToJson(_AvailabilityDay instance) =>
    <String, dynamic>{'date': instance.date, 'slots': instance.slots};

_MedicalRecord _$MedicalRecordFromJson(Map<String, dynamic> json) =>
    _MedicalRecord(
      id: (json['id'] as num).toInt(),
      appointmentId: (json['appointmentId'] as num).toInt(),
      doctorName: json['doctorName'] as String,
      chiefComplaint: json['chiefComplaint'] as String?,
      diagnosis: json['diagnosis'] as String,
      notes: json['notes'] as String?,
      prescription: json['prescription'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$MedicalRecordToJson(_MedicalRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'appointmentId': instance.appointmentId,
      'doctorName': instance.doctorName,
      'chiefComplaint': instance.chiefComplaint,
      'diagnosis': instance.diagnosis,
      'notes': instance.notes,
      'prescription': instance.prescription,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

_DoctorPatient _$DoctorPatientFromJson(Map<String, dynamic> json) =>
    _DoctorPatient(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      documentType: $enumDecodeNullable(
        _$DocumentTypeEnumMap,
        json['documentType'],
      ),
      documentNumber: json['documentNumber'] as String?,
      phone: json['phone'] as String?,
      appointments: (json['appointments'] as num?)?.toInt() ?? 0,
      lastAppointmentAt: json['lastAppointmentAt'] == null
          ? null
          : DateTime.parse(json['lastAppointmentAt'] as String),
    );

Map<String, dynamic> _$DoctorPatientToJson(_DoctorPatient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'documentType': _$DocumentTypeEnumMap[instance.documentType],
      'documentNumber': instance.documentNumber,
      'phone': instance.phone,
      'appointments': instance.appointments,
      'lastAppointmentAt': instance.lastAppointmentAt?.toIso8601String(),
    };

_CompleteAppointment _$CompleteAppointmentFromJson(Map<String, dynamic> json) =>
    _CompleteAppointment(
      chiefComplaint: json['chiefComplaint'] as String?,
      diagnosis: json['diagnosis'] as String?,
      notes: json['notes'] as String?,
      prescription: json['prescription'] as String?,
    );

Map<String, dynamic> _$CompleteAppointmentToJson(
  _CompleteAppointment instance,
) => <String, dynamic>{
  'chiefComplaint': ?instance.chiefComplaint,
  'diagnosis': ?instance.diagnosis,
  'notes': ?instance.notes,
  'prescription': ?instance.prescription,
};
