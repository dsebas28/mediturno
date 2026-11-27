package com.mediturno.schedules.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.mediturno.schedules.entity.AvailabilityType;
import java.time.LocalDate;
import java.time.LocalTime;

public record AvailabilityResponse(
        Long id,
        LocalDate date,
        @JsonFormat(pattern = "HH:mm") LocalTime startTime,
        @JsonFormat(pattern = "HH:mm") LocalTime endTime,
        AvailabilityType type,
        Integer slotMinutes,
        String reason,
        boolean wholeDay) {
}
