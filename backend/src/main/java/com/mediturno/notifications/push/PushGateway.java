package com.mediturno.notifications.push;

import java.util.Collection;
import java.util.Map;
import java.util.Set;

/**
 * Envío de notificaciones push. Abstracción para no acoplar el dominio a Firebase y poder
 * funcionar (y probarse) sin credenciales.
 */
public interface PushGateway {

    /**
     * @return tokens inválidos o desregistrados (el llamador debe eliminarlos)
     * @throws PushException si el envío falló por un problema transitorio (se reintentará)
     */
    PushResult send(Collection<String> tokens, String title, String body, Map<String, String> data);

    /** {@code true} si los push salen realmente del servidor (Firebase configurado). */
    boolean isEnabled();

    record PushResult(int delivered, Set<String> invalidTokens) {
        public static PushResult none() {
            return new PushResult(0, Set.of());
        }
    }

    class PushException extends RuntimeException {
        public PushException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}
