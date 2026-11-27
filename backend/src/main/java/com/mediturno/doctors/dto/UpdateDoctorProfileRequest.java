package com.mediturno.doctors.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Datos que el médico puede editar. Nombre, registro profesional y especialidades
 * los gestiona el administrador (son verificables).
 */
public record UpdateDoctorProfileRequest(
        @Size(max = 2000, message = "La presentación admite máximo 2000 caracteres")
        String bio,

        @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos")
        String phone,

        @Min(value = 10, message = "La consulta dura mínimo 10 minutos")
        @Max(value = 240, message = "La consulta dura máximo 240 minutos")
        int consultationMinutes) {
}
