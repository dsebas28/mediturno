package com.mediturno.appointments.dto;

import jakarta.validation.constraints.NotNull;
import java.time.OffsetDateTime;

/** Nuevo turno para una cita (mismo médico y especialidad). */
public record RescheduleRequest(
        @NotNull(message = "La nueva fecha y hora son obligatorias")
        OffsetDateTime startAt) {
}
