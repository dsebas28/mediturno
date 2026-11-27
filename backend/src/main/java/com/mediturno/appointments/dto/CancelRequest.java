package com.mediturno.appointments.dto;

import jakarta.validation.constraints.Size;

public record CancelRequest(
        @Size(max = 500, message = "El motivo admite máximo 500 caracteres")
        String reason) {
}
