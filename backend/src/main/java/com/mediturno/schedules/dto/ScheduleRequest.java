package com.mediturno.schedules.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import java.time.LocalTime;

/** Crear o modificar una franja semanal. Las reglas entre campos se validan en el servicio. */
public record ScheduleRequest(
        @Schema(description = "1 = lunes … 7 = domingo", example = "1")
        @NotNull(message = "El día es obligatorio")
        @Min(value = 1, message = "Día inválido")
        @Max(value = 7, message = "Día inválido")
        Integer dayOfWeek,

        @Schema(type = "string", example = "08:00")
        @NotNull(message = "La hora de inicio es obligatoria")
        @JsonFormat(pattern = "HH:mm")
        LocalTime startTime,

        @Schema(type = "string", example = "12:00")
        @NotNull(message = "La hora de fin es obligatoria")
        @JsonFormat(pattern = "HH:mm")
        LocalTime endTime,

        @Schema(example = "30")
        @NotNull(message = "La duración del turno es obligatoria")
        @Min(value = 10, message = "El turno dura mínimo 10 minutos")
        @Max(value = 240, message = "El turno dura máximo 240 minutos")
        Integer slotMinutes,

        @Schema(description = "Desde cuándo aplica; por defecto hoy")
        LocalDate validFrom,

        @Schema(description = "Hasta cuándo aplica; vacío = indefinido")
        LocalDate validTo) {
}
