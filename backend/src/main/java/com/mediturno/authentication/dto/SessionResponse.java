package com.mediturno.authentication.dto;

import java.time.Instant;
import java.util.UUID;

/**
 * Sesión activa del usuario (una familia de refresh tokens).
 *
 * @param id             identificador de la sesión (para cerrarla)
 * @param device         dispositivo informado al iniciar sesión
 * @param ipAddress      última IP desde la que se renovó
 * @param lastActivityAt última emisión de tokens en esta sesión
 * @param expiresAt      vencimiento si no se vuelve a usar
 */
public record SessionResponse(UUID id, String device, String ipAddress, Instant lastActivityAt, Instant expiresAt) {
}
