package com.mediturno.appointments.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.OffsetDateTime;

/** Reserva de una cita. {@code startAt} debe coincidir exactamente con un turno disponible. */
public record BookAppointmentRequest(
        @NotNull(message = "El médico es obligatorio")
        Long doctorId,

        @NotNull(message = "La especialidad es obligatoria")
        Long specialtyId,

        @Schema(example = "2030-03-04T08:00:00-05:00")
        @NotNull(message = "La fecha y hora son obligatorias")
        OffsetDateTime startAt,

        @Size(max = 500, message = "El motivo admite máximo 500 caracteres")
        String reason) {
}
