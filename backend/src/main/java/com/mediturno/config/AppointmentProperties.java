package com.mediturno.config;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Reglas de agendamiento (prefijo {@code app.appointments}).
 *
 * @param minLeadTime                anticipación mínima para reservar (no se ofrecen turnos más cercanos)
 * @param bookingHorizonDays         hasta cuántos días hacia adelante se puede reservar
 * @param maxQueryDays               rango máximo de días por consulta de disponibilidad
 * @param patientCancellationCutoff  el paciente puede cancelar o reprogramar hasta este tiempo antes de la cita
 */
@Validated
@ConfigurationProperties(prefix = "app.appointments")
public record AppointmentProperties(
        @NotNull Duration minLeadTime,
        @Min(1) int bookingHorizonDays,
        @Min(1) int maxQueryDays,
        @NotNull Duration patientCancellationCutoff) {
}
