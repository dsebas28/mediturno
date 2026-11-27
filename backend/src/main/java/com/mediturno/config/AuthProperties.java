package com.mediturno.config;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Parámetros de autenticación (prefijo {@code app.auth}).
 *
 * @param jwtSecret          secreto HMAC en Base64 (mínimo 256 bits). Siempre por variable de entorno.
 * @param issuer             emisor ({@code iss}) de los access tokens
 * @param accessTokenTtl     vigencia del access token
 * @param refreshTokenTtl    vigencia del refresh token
 * @param maxFailedAttempts  intentos fallidos de login antes del bloqueo temporal
 * @param lockDuration       duración del bloqueo temporal
 * @param passwordResetTtl   vigencia del código de recuperación de contraseña
 * @param consentVersion     versión vigente de la política de tratamiento de datos (Ley 1581)
 */
@Validated
@ConfigurationProperties(prefix = "app.auth")
public record AuthProperties(
        @NotBlank String jwtSecret,
        @NotBlank String issuer,
        @NotNull Duration accessTokenTtl,
        @NotNull Duration refreshTokenTtl,
        @Min(1) int maxFailedAttempts,
        @NotNull Duration lockDuration,
        @NotNull Duration passwordResetTtl,
        @NotBlank String consentVersion) {
}
