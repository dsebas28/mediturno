package com.mediturno.patients.dto;

import com.mediturno.patients.entity.Gender;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Datos personales editables por el paciente (el documento de identidad no se modifica). */
public record UpdatePatientProfileRequest(
        @NotBlank(message = "El nombre es obligatorio")
        @Size(max = 80, message = "El nombre admite máximo 80 caracteres")
        String firstName,

        @NotBlank(message = "El apellido es obligatorio")
        @Size(max = 80, message = "El apellido admite máximo 80 caracteres")
        String lastName,

        @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos")
        String phone,

        @Past(message = "La fecha de nacimiento debe ser anterior a hoy")
        LocalDate birthDate,

        Gender gender,

        @Size(max = 100, message = "La EPS admite máximo 100 caracteres")
        String eps,

        @Size(max = 120, message = "El contacto de emergencia admite máximo 120 caracteres")
        String emergencyContactName,

        @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono de emergencia debe tener entre 7 y 15 dígitos")
        String emergencyContactPhone) {
}
