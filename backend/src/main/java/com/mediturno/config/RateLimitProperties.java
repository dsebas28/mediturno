package com.mediturno.config;

import jakarta.validation.constraints.Min;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Límite de peticiones a los endpoints públicos de autenticación (prefijo {@code app.rate-limit}).
 *
 * @param enabled                 activa o desactiva el límite
 * @param authRequestsPerMinute   peticiones permitidas por minuto, por IP y por endpoint
 */
@Validated
@ConfigurationProperties(prefix = "app.rate-limit")
public record RateLimitProperties(boolean enabled, @Min(1) int authRequestsPerMinute) {
}
