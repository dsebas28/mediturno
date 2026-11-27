package com.mediturno.config;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Notificaciones (prefijo {@code app.notifications}).
 *
 * @param reminderOffsets  antelaciones de los recordatorios (p. ej. 24h y 1h antes de la cita)
 * @param dispatchInterval frecuencia del envío de pendientes
 * @param batchSize        máximo de notificaciones por ciclo de envío
 * @param maxAttempts      intentos de push antes de marcar FAILED
 */
@Validated
@ConfigurationProperties(prefix = "app.notifications")
public record NotificationProperties(
        @NotNull List<Duration> reminderOffsets,
        @NotNull Duration dispatchInterval,
        @Min(1) int batchSize,
        @Min(1) int maxAttempts) {
}
