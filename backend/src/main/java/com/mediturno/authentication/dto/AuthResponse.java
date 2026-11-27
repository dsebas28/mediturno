package com.mediturno.authentication.dto;

import io.swagger.v3.oas.annotations.media.Schema;

/** Par de tokens emitido en registro, login y refresh. */
public record AuthResponse(
        @Schema(description = "JWT de corta duración para el header Authorization")
        String accessToken,
        @Schema(description = "Token opaco para renovar la sesión (se rota en cada uso)")
        String refreshToken,
        @Schema(example = "Bearer")
        String tokenType,
        @Schema(description = "Segundos de vigencia del access token", example = "900")
        long expiresIn) {

    public static AuthResponse bearer(String accessToken, String refreshToken, long expiresIn) {
        return new AuthResponse(accessToken, refreshToken, "Bearer", expiresIn);
    }

    @Override
    public String toString() {
        return "AuthResponse[tokenType=" + tokenType + ", expiresIn=" + expiresIn + "]";
    }
}
