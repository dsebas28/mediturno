package com.mediturno.appointments.service;

import com.mediturno.appointments.dto.AppointmentResponse;
import com.mediturno.appointments.dto.BookAppointmentRequest;
import com.mediturno.appointments.dto.CancelRequest;
import com.mediturno.appointments.dto.CompleteRequest;
import com.mediturno.appointments.dto.DoctorPatientResponse;
import com.mediturno.appointments.dto.MedicalRecordResponse;
import com.mediturno.appointments.dto.RescheduleRequest;
import com.mediturno.appointments.entity.Appointment;
import com.mediturno.appointments.entity.AppointmentStatus;
import com.mediturno.appointments.repository.AppointmentRepository;
import com.mediturno.appointments.service.AppointmentAccess.Viewer;
import com.mediturno.appointments.service.SlotCalculator.Slot;
import com.mediturno.common.audit.AuditService;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.config.AppointmentProperties;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.doctors.repository.DoctorRepository;
import com.mediturno.doctors.service.DoctorService;
import com.mediturno.exceptions.ApiException;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ConflictException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.medicalrecords.entity.MedicalRecord;
import com.mediturno.medicalrecords.repository.MedicalRecordRepository;
import com.mediturno.patients.entity.Patient;
import com.mediturno.patients.service.PatientService;
import com.mediturno.security.AuthenticatedUser;
import com.mediturno.security.CurrentUser;
import com.mediturno.specialties.entity.Specialty;
import com.mediturno.specialties.repository.SpecialtyRepository;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Ciclo de vida de las citas.
 *
 * <p><b>Anti doble reserva</b> (tres capas):</p>
 * <ol>
 *   <li>La fila del médico se bloquea ({@code SELECT … FOR UPDATE}) durante la reserva: las reservas
 *       concurrentes con el mismo médico se procesan en serie.</li>
 *   <li>Con el bloqueo tomado, se recalculan los turnos libres y el solicitado debe estar entre ellos.</li>
 *   <li>Las restricciones {@code EXCLUDE} de PostgreSQL rechazan cualquier solapamiento que escape a
 *       lo anterior (se traduce a 409 {@code SLOT_UNAVAILABLE}).</li>
 * </ol>
 */
@Service
@RequiredArgsConstructor
public class AppointmentService {

    private static final String ENTITY = "Appointment";

    private final AppointmentRepository appointments;
    private final DoctorRepository doctors;
    private final SpecialtyRepository specialties;
    private final MedicalRecordRepository medicalRecords;
    private final PatientService patientService;
    private final DoctorService doctorService;
    private final AvailabilityService availability;
    private final AppointmentAccess access;
    private final AppointmentProperties properties;
    private final CurrentUser currentUser;
    private final AuditService audit;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    // ================================================================== paciente

    @Transactional
    public AppointmentResponse book(BookAppointmentRequest request) {
        Patient patient = patientService.currentPatient();
        Appointment created = createBooking(patient, request.doctorId(), request.specialtyId(),
                request.startAt().toInstant(), request.reason(), null);
        publish(AppointmentEvent.Type.CREATED, created);
        return toResponse(created, Viewer.PATIENT, false);
    }

    /** Reprogramar = cancelar la original y reservar la nueva en UNA transacción (todo o nada). */
    @Transactional
    public AppointmentResponse reschedule(Long id, RescheduleRequest request) {
        AuthenticatedUser user = currentUser.require();
        Appointment original = load(id);
        if (access.viewerOf(original, user) != Viewer.PATIENT) {
            throw new ApiException(ErrorCode.ACCESS_DENIED, "Solo el paciente puede reprogramar su cita.");
        }
        Instant now = clock.instant();
        requirePatientCutoff(original, now, "reprogramar");
        Instant newStart = request.startAt().toInstant();
        if (newStart.equals(original.getStartAt())) {
            throw new BusinessRuleException("Elige un horario diferente al actual.");
        }
        // Bloquear al médico antes de liberar el turno original: nadie más reserva en medio.
        lockActiveDoctor(original.getDoctor().getId());
        original.cancel(user.id(), "Reprogramada por el paciente", now);
        appointments.flush();

        Appointment created = createBooking(original.getPatient(), original.getDoctor().getId(),
                original.getSpecialty().getId(), newStart, original.getReason(), original);
        publish(AppointmentEvent.Type.RESCHEDULED, created);
        return toResponse(created, Viewer.PATIENT, false);
    }

    @Transactional(readOnly = true)
    public PageResponse<AppointmentResponse> myUpcoming(Pageable pageable) {
        return patientPage(appointments.findUpcomingForPatient(
                patientService.currentPatient().getId(), clock.instant(), AppointmentStatus.ACTIVE, pageable));
    }

    @Transactional(readOnly = true)
    public PageResponse<AppointmentResponse> myHistory(Pageable pageable) {
        return patientPage(appointments.findHistoryForPatient(
                patientService.currentPatient().getId(), clock.instant(), AppointmentStatus.ACTIVE, pageable));
    }

    // ================================================================== cualquier participante

    @Transactional(readOnly = true)
    public AppointmentResponse get(Long id) {
        Appointment appointment = load(id);
        Viewer viewer = access.viewerOf(appointment, currentUser.require());
        return toResponse(appointment, viewer, medicalRecords.existsByAppointmentId(id));
    }

    @Transactional
    public AppointmentResponse cancel(Long id, CancelRequest request) {
        AuthenticatedUser user = currentUser.require();
        Appointment appointment = load(id);
        Viewer viewer = access.viewerOf(appointment, user);
        Instant now = clock.instant();
        if (viewer == Viewer.PATIENT) {
            requirePatientCutoff(appointment, now, "cancelar");
        }
        appointment.cancel(user.id(), request == null ? null : request.reason(), now);
        audit.record("APPOINTMENT_CANCELLED", ENTITY, id, Map.of("by", viewer.name()));
        publish(AppointmentEvent.Type.CANCELLED, appointment);
        return toResponse(appointment, viewer, false);
    }

    // ================================================================== médico

    @Transactional
    public AppointmentResponse confirm(Long id) {
        Appointment appointment = loadAsDoctor(id);
        appointment.confirm(clock.instant());
        audit.record("APPOINTMENT_CONFIRMED", ENTITY, id, null);
        publish(AppointmentEvent.Type.CONFIRMED, appointment);
        return toResponse(appointment, Viewer.DOCTOR, false);
    }

    /** Registra la atención y, si se envían datos clínicos, la historia clínica (diagnóstico obligatorio). */
    @Transactional
    public AppointmentResponse complete(Long id, CompleteRequest request) {
        Appointment appointment = loadAsDoctor(id);
        appointment.complete(clock.instant());
        boolean withRecord = request != null && request.hasClinicalData();
        if (withRecord) {
            if (request.diagnosis() == null || request.diagnosis().isBlank()) {
                throw new BusinessRuleException("El diagnóstico es obligatorio al registrar la atención.");
            }
            medicalRecords.save(MedicalRecord.of(appointment, request.chiefComplaint(), request.diagnosis(),
                    request.notes(), request.prescription()));
        }
        // Nunca se audita el contenido clínico: solo que existe.
        audit.record("APPOINTMENT_COMPLETED", ENTITY, id, Map.of("medicalRecord", withRecord));
        publish(AppointmentEvent.Type.COMPLETED, appointment);
        return toResponse(appointment, Viewer.DOCTOR, withRecord);
    }

    @Transactional
    public AppointmentResponse markNoShow(Long id) {
        Appointment appointment = loadAsDoctor(id);
        appointment.markNoShow(clock.instant());
        audit.record("APPOINTMENT_NO_SHOW", ENTITY, id, null);
        publish(AppointmentEvent.Type.NO_SHOW, appointment);
        return toResponse(appointment, Viewer.DOCTOR, false);
    }

    /** Agenda del médico entre dos fechas locales (incluidas). */
    @Transactional(readOnly = true)
    public List<AppointmentResponse> doctorAgenda(LocalDate from, LocalDate to) {
        Doctor doctor = doctorService.currentDoctor();
        LocalDate start = from != null ? from : availability.today();
        LocalDate end = to != null ? to : start.plusDays(6);
        if (end.isBefore(start) || end.isAfter(start.plusDays(properties.maxQueryDays() - 1L))) {
            throw new BusinessRuleException(
                    "El rango debe ser válido y de máximo %d días.".formatted(properties.maxQueryDays()));
        }
        ZoneId zone = availability.zone();
        List<Appointment> list = appointments.findForDoctorBetween(doctor.getId(),
                start.atStartOfDay(zone).toInstant(), end.plusDays(1).atStartOfDay(zone).toInstant());
        Set<Long> withRecord = idsWithRecord(list);
        return list.stream().map(a -> toResponse(a, Viewer.DOCTOR, withRecord.contains(a.getId()))).toList();
    }

    @Transactional(readOnly = true)
    public List<DoctorPatientResponse> myPatients() {
        return appointments.findPatientsOfDoctor(doctorService.currentDoctor().getId());
    }

    // ================================================================== administración

    /** Búsqueda administrativa: filtros opcionales por estado, médico, fechas (locales) y paciente. */
    @Transactional(readOnly = true)
    public PageResponse<AppointmentResponse> adminSearch(AppointmentStatus status, Long doctorId, LocalDate from,
                                                         LocalDate to, String patientText, Pageable pageable) {
        ZoneId zone = availability.zone();
        org.springframework.data.jpa.domain.Specification<Appointment> spec = (root, query, cb) -> {
            List<jakarta.persistence.criteria.Predicate> p = new java.util.ArrayList<>();
            if (status != null) {
                p.add(cb.equal(root.get("status"), status));
            }
            if (doctorId != null) {
                p.add(cb.equal(root.get("doctor").get("id"), doctorId));
            }
            if (from != null) {
                p.add(cb.greaterThanOrEqualTo(root.get("startAt"), from.atStartOfDay(zone).toInstant()));
            }
            if (to != null) {
                p.add(cb.lessThan(root.get("startAt"), to.plusDays(1).atStartOfDay(zone).toInstant()));
            }
            if (patientText != null && !patientText.isBlank()) {
                String like = "%" + patientText.trim().toLowerCase().replace("%", "\\%").replace("_", "\\_") + "%";
                var patient = root.get("patient");
                p.add(cb.or(
                        cb.like(cb.lower(cb.concat(cb.concat(patient.get("firstName"), " "), patient.get("lastName"))), like, '\\'),
                        cb.like(cb.lower(patient.get("documentNumber")), like, '\\')));
            }
            return cb.and(p.toArray(jakarta.persistence.criteria.Predicate[]::new));
        };
        Page<Appointment> page = appointments.findAll(spec, pageable);
        Set<Long> withRecord = idsWithRecord(page.getContent());
        return PageResponse.from(page, a -> toResponse(a, Viewer.ADMIN, withRecord.contains(a.getId())));
    }

    // ================================================================== historia clínica

    /**
     * Solo el paciente titular y el médico de la cita. El ADMIN recibe 403 aunque pueda ver la cita:
     * privacidad desde el diseño (Ley 1581, datos sensibles). Cada lectura queda auditada.
     */
    @Transactional
    public MedicalRecordResponse medicalRecord(Long appointmentId) {
        Appointment appointment = load(appointmentId);
        Viewer viewer = access.viewerOf(appointment, currentUser.require());
        if (viewer == Viewer.ADMIN) {
            throw new ApiException(ErrorCode.ACCESS_DENIED,
                    "La información clínica solo es visible para el paciente y su médico tratante.");
        }
        MedicalRecord record = medicalRecords.findByAppointmentId(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Registro de atención"));
        audit.record("MEDICAL_RECORD_VIEWED", "MedicalRecord", record.getId(), Map.of("by", viewer.name()));
        Doctor doctor = appointment.getDoctor();
        return new MedicalRecordResponse(record.getId(), appointmentId,
                doctor.getFirstName() + " " + doctor.getLastName(), record.getChiefComplaint(),
                record.getDiagnosis(), record.getNotes(), record.getPrescription(), record.getCreatedAt());
    }

    // ================================================================== internos

    private Appointment createBooking(Patient patient, Long doctorId, Long specialtyId, Instant start,
                                      String reason, Appointment rescheduledFrom) {
        Doctor doctor = lockActiveDoctor(doctorId);
        if (!doctor.offers(specialtyId)) {
            throw new BusinessRuleException("El médico no atiende la especialidad seleccionada.");
        }
        Specialty specialty = specialties.findById(specialtyId).filter(Specialty::isActive)
                .orElseThrow(() -> new ResourceNotFoundException("Especialidad"));

        LocalDate date = start.atZone(availability.zone()).toLocalDate();
        if (date.isAfter(availability.today().plusDays(properties.bookingHorizonDays()))) {
            throw new BusinessRuleException(
                    "Solo se puede reservar con %d días de anticipación.".formatted(properties.bookingHorizonDays()));
        }
        // Con el médico bloqueado, se recalcula: el turno debe seguir libre en este instante.
        Slot slot = availability.freeSlots(doctorId, date, date).getOrDefault(date, List.of()).stream()
                .filter(s -> s.start().equals(start))
                .findFirst()
                .orElseThrow(() -> new ConflictException(ErrorCode.SLOT_UNAVAILABLE));

        Appointment appointment = appointments.saveAndFlush(
                Appointment.book(patient, doctor, specialty, slot.start(), slot.end(), reason, rescheduledFrom));
        audit.record(rescheduledFrom == null ? "APPOINTMENT_CREATED" : "APPOINTMENT_RESCHEDULED", ENTITY,
                appointment.getId(), rescheduledFrom == null ? null : Map.of("from", rescheduledFrom.getId()));
        return appointment;
    }

    private Doctor lockActiveDoctor(Long doctorId) {
        return doctors.findByIdForUpdate(doctorId).filter(Doctor::isActive)
                .orElseThrow(() -> new ResourceNotFoundException("Médico"));
    }

    private Appointment load(Long id) {
        return appointments.findDetailById(id).orElseThrow(() -> new ResourceNotFoundException("Cita"));
    }

    private Appointment loadAsDoctor(Long id) {
        Appointment appointment = load(id);
        if (access.viewerOf(appointment, currentUser.require()) != Viewer.DOCTOR) {
            throw new ApiException(ErrorCode.ACCESS_DENIED, "Solo el médico de la cita puede realizar esta acción.");
        }
        return appointment;
    }

    private void requirePatientCutoff(Appointment appointment, Instant now, String action) {
        if (appointment.getStatus().isActive() && !appointment.hasStarted(now)
                && !access.patientWithinCutoff(appointment, now)) {
            throw new BusinessRuleException("Solo puedes %s hasta %d horas antes de la cita."
                    .formatted(action, access.patientCutoff().toHours()));
        }
    }

    private PageResponse<AppointmentResponse> patientPage(Page<Appointment> page) {
        Set<Long> withRecord = idsWithRecord(page.getContent());
        return PageResponse.from(page, a -> toResponse(a, Viewer.PATIENT, withRecord.contains(a.getId())));
    }

    private Set<Long> idsWithRecord(List<Appointment> list) {
        List<Long> completed = list.stream()
                .filter(a -> a.getStatus() == AppointmentStatus.COMPLETED)
                .map(Appointment::getId)
                .toList();
        return completed.isEmpty() ? Set.of() : medicalRecords.findAppointmentIdsWithRecord(completed);
    }

    private void publish(AppointmentEvent.Type type, Appointment appointment) {
        events.publishEvent(new AppointmentEvent(type, appointment.getId(), currentUser.id().orElse(null)));
    }

    private AppointmentResponse toResponse(Appointment a, Viewer viewer, boolean hasMedicalRecord) {
        Instant now = clock.instant();
        ZoneId zone = availability.zone();
        Patient p = a.getPatient();
        Doctor d = a.getDoctor();
        Specialty s = a.getSpecialty();
        return new AppointmentResponse(
                a.getId(),
                a.getStatus(),
                a.getStartAt().atZone(zone).toOffsetDateTime(),
                a.getEndAt().atZone(zone).toOffsetDateTime(),
                a.getReason(),
                a.getCancellationReason(),
                cancelledBy(a),
                a.getRescheduledFrom() == null ? null : a.getRescheduledFrom().getId(),
                hasMedicalRecord,
                new AppointmentResponse.DoctorRef(d.getId(), d.getFirstName(), d.getLastName()),
                new AppointmentResponse.SpecialtyRef(s.getId(), s.getName(), s.getIcon()),
                new AppointmentResponse.PatientRef(p.getId(), p.getFirstName(), p.getLastName(), p.getDocumentType(),
                        p.getDocumentNumber(), p.getBirthDate(), p.getPhone(), p.getEps()),
                new AppointmentResponse.Actions(
                        access.canCancel(a, viewer, now),
                        access.canReschedule(a, viewer, now),
                        access.canConfirm(a, viewer, now),
                        access.canClose(a, viewer, now),
                        access.canClose(a, viewer, now)));
    }

    /** Quién canceló, sin exponer ids de usuario: PATIENT, DOCTOR o ADMIN. */
    private static String cancelledBy(Appointment a) {
        Long by = a.getCancelledByUserId();
        if (by == null) {
            return null;
        }
        if (by.equals(a.getPatient().getUser().getId())) {
            return "PATIENT";
        }
        if (by.equals(a.getDoctor().getUser().getId())) {
            return "DOCTOR";
        }
        return "ADMIN";
    }
}
