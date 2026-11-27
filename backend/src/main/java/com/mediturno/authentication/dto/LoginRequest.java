package com.mediturno.authentication.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LoginRequest(
        @Schema(example = "paciente1@mediturno.dev")
        @NotBlank(message = "El correo es obligatorio")
        @Size(max = 254, message = "El correo es demasiado largo")
        String email,

        @Schema(example = "MediTurno2026*")
        @NotBlank(message = "La contraseña es obligatoria")
        @Size(max = 72, message = "La contraseña es demasiado larga")
        String password,

        @Schema(description = "Nombre del dispositivo para el listado de sesiones", example = "Android · Pixel 8")
        @Size(max = 100, message = "El nombre del dispositivo es demasiado largo")
        String deviceName) {

    @Override
    public String toString() {
        return "LoginRequest[email=" + email + ", password=***]";
    }
}
