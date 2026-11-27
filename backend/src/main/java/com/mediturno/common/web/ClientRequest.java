package com.mediturno.common.web;

import jakarta.servlet.http.HttpServletRequest;
import java.util.Optional;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * Datos del cliente de la petición HTTP en curso.
 *
 * <p>La IP es {@code getRemoteAddr()}: en producción, detrás de un proxy, Spring la corrige con
 * {@code server.forward-headers-strategy}. Nunca se confía directamente en X-Forwarded-For.</p>
 */
public final class ClientRequest {

    private static final int MAX_DEVICE = 255;

    private ClientRequest() {
    }

    public static String ipAddress() {
        return current().map(HttpServletRequest::getRemoteAddr).orElse(null);
    }

    /** Nombre de dispositivo informado por la app o, en su defecto, el User-Agent. */
    public static String device(String declaredDevice) {
        String value = declaredDevice != null && !declaredDevice.isBlank()
                ? declaredDevice.trim()
                : current().map(r -> r.getHeader("User-Agent")).orElse(null);
        if (value == null) {
            return null;
        }
        return value.length() <= MAX_DEVICE ? value : value.substring(0, MAX_DEVICE);
    }

    private static Optional<HttpServletRequest> current() {
        return RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes
                ? Optional.of(attributes.getRequest())
                : Optional.empty();
    }
}
