package com.mediturno.schedules.service;

import com.mediturno.common.audit.AuditService;
import com.mediturno.config.AppProperties;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.doctors.mapper.DoctorMapper;
import com.mediturno.doctors.service.DoctorService;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.schedules.dto.AvailabilityRequest;
import com.mediturno.schedules.dto.AvailabilityResponse;
import com.mediturno.schedules.dto.ScheduleRequest;
import com.mediturno.schedules.dto.ScheduleResponse;
import com.mediturno.schedules.entity.Availability;
import com.mediturno.schedules.entity.AvailabilityType;
import com.mediturno.schedules.entity.Schedule;
import com.mediturno.schedules.repository.AvailabilityRepository;
import com.mediturno.schedules.repository.ScheduleRepository;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Gestión de la agenda por parte del propio médico: franjas semanales y excepciones por fecha.
 *
 * <p>Todas las operaciones se limitan al médico autenticado: un id ajeno responde 404.
 * El solapamiento de franjas lo garantiza la restricción {@code ex_schedules_overlap} de la BD
 * (se traduce a 409); aquí se validan las reglas que la BD no puede expresar con buen mensaje.</p>
 */
@Service
@RequiredArgsConstructor
public class DoctorAgendaService {

    private static final int MAX_DAYS_AHEAD = 365;

    private final DoctorService doctorService;
    private final ScheduleRepository schedules;
    private final AvailabilityRepository availabilities;
    private final DoctorMapper mapper;
    private final AuditService audit;
    private final AppProperties appProperties;
    private final Clock clock;

    // ------------------------------------------------------------------ franjas semanales

    @Transactional(readOnly = true)
    public List<ScheduleResponse> mySchedules() {
        return mapper.toScheduleResponses(
                schedules.findByDoctorIdOrderByDayOfWeekAscStartTimeAsc(doctorService.currentDoctor().getId()));
    }

    @Transactional
    public ScheduleResponse createSchedule(ScheduleRequest request) {
        Doctor doctor = doctorService.currentDoctor();
        LocalDate validFrom = request.validFrom() != null ? request.validFrom() : today();
        validateSchedule(request, validFrom);
        Schedule schedule = schedules.saveAndFlush(Schedule.create(doctor, request.dayOfWeek(), request.startTime(),
                request.endTime(), request.slotMinutes(), validFrom, request.validTo()));
        audit.record("SCHEDULE_CREATED", "Schedule", schedule.getId(), Map.of("doctorId", doctor.getId()));
        return mapper.toResponse(schedule);
    }

    @Transactional
    public ScheduleResponse updateSchedule(Long id, ScheduleRequest request) {
        Doctor doctor = doctorService.currentDoctor();
        Schedule schedule = schedules.findByIdAndDoctorId(id, doctor.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Horario"));
        LocalDate validFrom = request.validFrom() != null ? request.validFrom() : schedule.getValidFrom();
        validateSchedule(request, validFrom);
        schedule.update(request.dayOfWeek(), request.startTime(), request.endTime(), request.slotMinutes(),
                validFrom, request.validTo());
        // flush inmediato: si choca con otra franja, el 409 sale aquí y no al confirmar la transacción
        schedules.saveAndFlush(schedule);
        audit.record("SCHEDULE_UPDATED", "Schedule", schedule.getId(), Map.of("doctorId", doctor.getId()));
        return mapper.toResponse(schedule);
    }

    @Transactional
    public void deleteSchedule(Long id) {
        Doctor doctor = doctorService.currentDoctor();
        Schedule schedule = schedules.findByIdAndDoctorId(id, doctor.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Horario"));
        schedules.delete(schedule);
        audit.record("SCHEDULE_DELETED", "Schedule", id, Map.of("doctorId", doctor.getId()));
    }

    // ------------------------------------------------------------------ excepciones por fecha

    @Transactional(readOnly = true)
    public List<AvailabilityResponse> myAvailability(LocalDate from, LocalDate to) {
        LocalDate start = from != null ? from : today();
        LocalDate end = to != null ? to : start.plusDays(90);
        if (end.isBefore(start)) {
            throw new BusinessRuleException("La fecha final debe ser posterior a la inicial.");
        }
        return availabilities.findByDoctorIdAndDateBetweenOrderByDateAscStartTimeAsc(
                        doctorService.currentDoctor().getId(), start, end).stream()
                .map(DoctorAgendaService::toResponse)
                .toList();
    }

    @Transactional
    public AvailabilityResponse createAvailability(AvailabilityRequest request) {
        Doctor doctor = doctorService.currentDoctor();
        validateAvailability(request);
        Availability availability = availabilities.save(Availability.create(doctor, request.date(),
                request.startTime(), request.endTime(), request.type(),
                request.type() == AvailabilityType.EXTRA ? request.slotMinutes() : null, request.reason()));
        audit.record("AVAILABILITY_CREATED", "Availability", availability.getId(),
                Map.of("doctorId", doctor.getId(), "type", request.type().name()));
        return toResponse(availability);
    }

    @Transactional
    public void deleteAvailability(Long id) {
        Doctor doctor = doctorService.currentDoctor();
        Availability availability = availabilities.findByIdAndDoctorId(id, doctor.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Bloqueo"));
        availabilities.delete(availability);
        audit.record("AVAILABILITY_DELETED", "Availability", id, Map.of("doctorId", doctor.getId()));
    }

    // ------------------------------------------------------------------ reglas

    private void validateSchedule(ScheduleRequest request, LocalDate validFrom) {
        validateTimeRange(request.startTime(), request.endTime(), request.slotMinutes());
        if (request.validTo() != null && request.validTo().isBefore(validFrom)) {
            throw new BusinessRuleException("La vigencia final no puede ser anterior a la inicial.");
        }
    }

    private void validateAvailability(AvailabilityRequest request) {
        LocalDate today = today();
        if (request.date().isBefore(today)) {
            throw new BusinessRuleException("No se pueden registrar excepciones en fechas pasadas.");
        }
        if (request.date().isAfter(today.plusDays(MAX_DAYS_AHEAD))) {
            throw new BusinessRuleException("Solo se puede planificar hasta un año hacia adelante.");
        }
        boolean hasStart = request.startTime() != null;
        if (hasStart != (request.endTime() != null)) {
            throw new BusinessRuleException("Indica hora de inicio y de fin, o ninguna para bloquear el día completo.");
        }
        if (request.type() == AvailabilityType.EXTRA) {
            if (!hasStart || request.slotMinutes() == null) {
                throw new BusinessRuleException("Una franja extra requiere hora de inicio, hora de fin y duración del turno.");
            }
            validateTimeRange(request.startTime(), request.endTime(), request.slotMinutes());
        } else if (hasStart && !request.endTime().isAfter(request.startTime())) {
            throw new BusinessRuleException("La hora de fin debe ser posterior a la de inicio.");
        }
    }

    private static void validateTimeRange(LocalTime start, LocalTime end, int slotMinutes) {
        if (!end.isAfter(start)) {
            throw new BusinessRuleException("La hora de fin debe ser posterior a la de inicio.");
        }
        if (Duration.between(start, end).toMinutes() < slotMinutes) {
            throw new BusinessRuleException("La franja debe durar al menos un turno completo.");
        }
    }

    private LocalDate today() {
        return LocalDate.now(clock.withZone(ZoneId.of(appProperties.timezone())));
    }

    private static AvailabilityResponse toResponse(Availability a) {
        return new AvailabilityResponse(a.getId(), a.getDate(), a.getStartTime(), a.getEndTime(), a.getType(),
                a.getSlotMinutes() == null ? null : a.getSlotMinutes().intValue(), a.getReason(), a.isWholeDay());
    }
}
