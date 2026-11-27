package com.mediturno.authentication.service;

import static com.mediturno.authentication.service.AuthAuditActions.ENTITY_USER;

import com.mediturno.authentication.dto.SessionResponse;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.audit.AuditService;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.security.CurrentUser;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Control de sesiones: el usuario ve sus dispositivos conectados y puede cerrar cualquiera. */
@Service
@RequiredArgsConstructor
public class SessionService {

    private final RefreshTokenRepository refreshTokens;
    private final CurrentUser currentUser;
    private final AuditService audit;
    private final Clock clock;

    @Transactional(readOnly = true)
    public List<SessionResponse> listMine() {
        Long userId = currentUser.require().id();
        return refreshTokens.findActiveByUser(userId, clock.instant()).stream()
                .map(t -> new SessionResponse(t.getFamilyId(), t.getDeviceInfo(), t.getIpAddress(),
                        t.getCreatedAt(), t.getExpiresAt()))
                .toList();
    }

    @Transactional
    public void revokeMine(UUID sessionId) {
        Long userId = currentUser.require().id();
        // 404 también si la sesión es de otro usuario: no se revela que existe.
        if (!refreshTokens.existsByFamilyIdAndUserId(sessionId, userId)) {
            throw new ResourceNotFoundException("Sesión");
        }
        refreshTokens.revokeFamily(sessionId, clock.instant());
        audit.recordFor(userId, AuthAuditActions.SESSION_REVOKED, ENTITY_USER, userId,
                Map.of("session", sessionId.toString()));
    }
}
