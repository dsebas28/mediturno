package com.mediturno.appointments.service;

import com.mediturno.appointments.dto.AvailabilityDayResponse;
import com.mediturno.appointments.dto.SlotResponse;
import com.mediturno.appointments.entity.AppointmentStatus;
import com.mediturno.appointments.repository.AppointmentRepository;
import com.mediturno.appointments.service.SlotCalculator.Slot;
import com.mediturno.config.AppProperties;
import com.mediturno.config.AppointmentProperties;
import com.mediturno.doctors.repository.DoctorRepository;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.schedules.entity.AvailabilityType;
import com.mediturno.schedules.repository.AvailabilityRepository;
import com.mediturno.schedules.repository.ScheduleRepository;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Turnos libres de un médico: reúne reglas, excepciones y citas activas de la BD y delega el
 * cálculo en {@link SlotCalculator}. Lo usan tanto la consulta pública como la reserva
 * (que vuelve a calcular dentro de su transacción, con el médico bloqueado).
 */
@Service
@RequiredArgsConstructor
public class AvailabilityService {

    private final DoctorRepository doctors;
    private final ScheduleRepository schedules;
    private final AvailabilityRepository exceptions;
    private final AppointmentRepository appointments;
    private final AppointmentProperties properties;
    private final AppProperties appProperties;
    private final Clock clock;

    /** Consulta pública: valida el médico y acota el rango al horizonte de reservas. */
    @Transactional(readOnly = true)
    public List<AvailabilityDayResponse> availabilityOf(Long doctorId, LocalDate from, LocalDate to) {
        doctors.findByIdAndActiveTrue(doctorId).orElseThrow(() -> new ResourceNotFoundException("Médico"));
        LocalDate today = today();
        LocalDate start = from == null || from.isBefore(today) ? today : from;
        LocalDate end = to == null ? start.plusDays(properties.maxQueryDays() - 1L) : to;
        if (end.isBefore(start)) {
            throw new BusinessRuleException("La fecha final debe ser posterior a la inicial.");
        }
        if (end.isAfter(start.plusDays(properties.maxQueryDays() - 1L))) {
            throw new BusinessRuleException(
                    "Se pueden consultar máximo %d días por solicitud.".formatted(properties.maxQueryDays()));
        }
        LocalDate horizon = today.plusDays(properties.bookingHorizonDays());
        if (end.isAfter(horizon)) {
            end = horizon;
        }
        if (start.isAfter(end)) {
            return List.of();
        }
        ZoneId zone = zone();
        return freeSlots(doctorId, start, end).entrySet().stream()
                .map(day -> new AvailabilityDayResponse(day.getKey(), day.getValue().stream()
                        .map(s -> new SlotResponse(s.start().atZone(zone).toOffsetDateTime(),
                                s.end().atZone(zone).toOffsetDateTime()))
                        .toList()))
                .toList();
    }

    /** Turnos libres por día en [from, to] (fechas locales del consultorio). */
    @Transactional(readOnly = true)
    public Map<LocalDate, List<Slot>> freeSlots(Long doctorId, LocalDate from, LocalDate to) {
        ZoneId zone = zone();
        Instant rangeStart = from.atStartOfDay(zone).toInstant();
        Instant rangeEnd = to.plusDays(1).atStartOfDay(zone).toInstant();

        List<SlotCalculator.WeeklyRule> rules = schedules.findCurrent(doctorId, from).stream()
                .map(s -> new SlotCalculator.WeeklyRule(s.getDayOfWeek(), s.getStartTime(), s.getEndTime(),
                        s.getSlotMinutes(), s.getValidFrom(), s.getValidTo()))
                .toList();
        List<SlotCalculator.DateException> dateExceptions = exceptions
                .findByDoctorIdAndDateBetweenOrderByDateAscStartTimeAsc(doctorId, from, to).stream()
                .map(e -> new SlotCalculator.DateException(e.getDate(), e.getStartTime(), e.getEndTime(),
                        e.getType() == AvailabilityType.BLOCKED,
                        e.getSlotMinutes() == null ? null : e.getSlotMinutes().intValue()))
                .toList();
        List<SlotCalculator.Busy> busy = appointments
                .findOverlapping(doctorId, rangeStart, rangeEnd, AppointmentStatus.ACTIVE).stream()
                .map(a -> new SlotCalculator.Busy(a.getStartAt(), a.getEndAt()))
                .toList();

        Instant earliest = clock.instant().plus(properties.minLeadTime());
        return SlotCalculator.compute(from, to, zone, rules, dateExceptions, busy, earliest);
    }

    public LocalDate today() {
        return LocalDate.now(clock.withZone(zone()));
    }

    public ZoneId zone() {
        return ZoneId.of(appProperties.timezone());
    }
}
