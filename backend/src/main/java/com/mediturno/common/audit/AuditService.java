package com.mediturno.common.audit;

import com.mediturno.security.CurrentUser;
import jakarta.servlet.http.HttpServletRequest;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * Registra operaciones sensibles. Toma automáticamente el usuario autenticado, la IP y el
 * User-Agent de la petición en curso (si la hay).
 */
@Service
@RequiredArgsConstructor
public class AuditService {

    private static final int USER_AGENT_MAX = 255;

    private final AuditLogRepository repository;
    private final CurrentUser currentUser;

    /** Registra dentro de la transacción actual: si la operación se revierte, el registro también. */
    @Transactional
    public void record(String action, String entityType, Long entityId, Map<String, Object> details) {
        save(currentUser.id().orElse(null), action, entityType, entityId, details);
    }

    /**
     * Igual que {@link #record}, pero con el usuario indicado explícitamente: para operaciones
     * anónimas en las que el usuario se conoce por otra vía (login, refresh, recuperación).
     */
    @Transactional
    public void recordFor(Long userId, String action, String entityType, Long entityId, Map<String, Object> details) {
        save(userId, action, entityType, entityId, details);
    }

    /**
     * Registra en una transacción propia, que persiste aunque la operación principal falle.
     * Útil para eventos de seguridad como un inicio de sesión fallido.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void recordIndependently(Long userId, String action, String entityType, Long entityId,
                                    Map<String, Object> details) {
        save(userId, action, entityType, entityId, details);
    }

    private void save(Long userId, String action, String entityType, Long entityId, Map<String, Object> details) {
        Optional<HttpServletRequest> request = currentRequest();
        repository.save(AuditLog.builder()
                .userId(userId)
                .action(action)
                .entityType(entityType)
                .entityId(entityId)
                .ipAddress(request.map(HttpServletRequest::getRemoteAddr).orElse(null))
                .userAgent(request.map(r -> truncate(r.getHeader("User-Agent"))).orElse(null))
                .details(details == null || details.isEmpty() ? null : details)
                .build());
    }

    private static Optional<HttpServletRequest> currentRequest() {
        return RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes
                ? Optional.of(attributes.getRequest())
                : Optional.empty();
    }

    private static String truncate(String value) {
        return value == null || value.length() <= USER_AGENT_MAX ? value : value.substring(0, USER_AGENT_MAX);
    }
}
