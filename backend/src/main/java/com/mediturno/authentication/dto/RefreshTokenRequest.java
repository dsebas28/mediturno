package com.mediturno.authentication.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Usado por {@code /auth/refresh} y {@code /auth/logout}. */
public record RefreshTokenRequest(
        @NotBlank(message = "El refresh token es obligatorio")
        @Size(max = 200, message = "Token inválido")
        String refreshToken) {

    @Override
    public String toString() {
        return "RefreshTokenRequest[refreshToken=***]";
    }
}
