package com.mediturno.authentication.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record ResetPasswordRequest(
        @Schema(description = "Código recibido por correo", example = "7KQ2M-9XH4P")
        @NotBlank(message = "El código es obligatorio")
        @Size(max = 20, message = "El código no es válido")
        String code,

        @NotBlank(message = "La nueva contraseña es obligatoria")
        @Pattern(regexp = PasswordPolicy.REGEX, message = PasswordPolicy.MESSAGE)
        String newPassword) {

    @Override
    public String toString() {
        return "ResetPasswordRequest[code=***, newPassword=***]";
    }
}
