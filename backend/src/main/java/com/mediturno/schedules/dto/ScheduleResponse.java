package com.mediturno.schedules.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import java.time.LocalDate;
import java.time.LocalTime;

/**
 * Franja semanal de atención.
 *
 * @param dayOfWeek ISO-8601: 1 = lunes … 7 = domingo
 */
public record ScheduleResponse(
        Long id,
        int dayOfWeek,
        @JsonFormat(pattern = "HH:mm") LocalTime startTime,
        @JsonFormat(pattern = "HH:mm") LocalTime endTime,
        int slotMinutes,
        LocalDate validFrom,
        LocalDate validTo) {
}
