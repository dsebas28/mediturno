package com.mediturno.authentication.dto;

import com.mediturno.patients.entity.DocumentType;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Registro de un paciente. Crea la cuenta (ROLE_PATIENT) y su perfil en una sola transacción. */
public record RegisterRequest(
        @Schema(example = "sofia.martinez@correo.com")
        @NotBlank(message = "El correo es obligatorio")
        @Email(message = "El correo no es válido")
        @Size(max = 254, message = "El correo es demasiado largo")
        String email,

        @Schema(example = "Segura2026")
        @NotBlank(message = "La contraseña es obligatoria")
        @Pattern(regexp = PasswordPolicy.REGEX, message = PasswordPolicy.MESSAGE)
        String password,

        @Schema(example = "Sofía")
        @NotBlank(message = "El nombre es obligatorio")
        @Size(max = 80, message = "El nombre admite máximo 80 caracteres")
        String firstName,

        @Schema(example = "Martínez")
        @NotBlank(message = "El apellido es obligatorio")
        @Size(max = 80, message = "El apellido admite máximo 80 caracteres")
        String lastName,

        @Schema(example = "CC")
        @NotNull(message = "El tipo de documento es obligatorio")
        DocumentType documentType,

        @Schema(example = "1000000001")
        @NotBlank(message = "El número de documento es obligatorio")
        @Pattern(regexp = "^[A-Za-z0-9]{4,20}$", message = "El documento debe tener entre 4 y 20 letras o números")
        String documentNumber,

        @Schema(example = "3001234567")
        @Pattern(regexp = "^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos")
        String phone,

        @Schema(example = "1994-03-12")
        @Past(message = "La fecha de nacimiento debe ser anterior a hoy")
        LocalDate birthDate,

        @Schema(description = "Autorización expresa para el tratamiento de datos personales (Ley 1581 de 2012)")
        @AssertTrue(message = "Debes aceptar la política de tratamiento de datos personales")
        boolean acceptPrivacyPolicy) {

    /** Evita que la contraseña aparezca en logs o trazas por accidente. */
    @Override
    public String toString() {
        return "RegisterRequest[email=" + email + ", password=***]";
    }
}
