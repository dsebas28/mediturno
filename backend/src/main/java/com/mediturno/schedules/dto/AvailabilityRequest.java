package com.mediturno.schedules.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.mediturno.schedules.entity.AvailabilityType;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.time.LocalTime;

/**
 * Bloqueo (BLOCKED) o franja extra (EXTRA) en una fecha. Un bloqueo sin horas cubre el día completo;
 * una franja extra exige horas y duración de turno.
 */
public record AvailabilityRequest(
        @NotNull(message = "La fecha es obligatoria")
        LocalDate date,

        @Schema(type = "string", example = "14:00")
        @JsonFormat(pattern = "HH:mm")
        LocalTime startTime,

        @Schema(type = "string", example = "17:00")
        @JsonFormat(pattern = "HH:mm")
        LocalTime endTime,

        @NotNull(message = "El tipo es obligatorio")
        AvailabilityType type,

        @Min(value = 10, message = "El turno dura mínimo 10 minutos")
        @Max(value = 240, message = "El turno dura máximo 240 minutos")
        Integer slotMinutes,

        @Size(max = 255, message = "El motivo admite máximo 255 caracteres")
        String reason) {
}
