package com.mediturno.authentication.service;

import com.mediturno.authentication.dto.AuthResponse;
import com.mediturno.authentication.entity.RefreshToken;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.web.ClientRequest;
import com.mediturno.config.AuthProperties;
import com.mediturno.security.JwtService;
import com.mediturno.security.SecureTokens;
import com.mediturno.users.entity.User;
import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/** Emite el par access token + refresh token y persiste el hash del refresh. */
@Component
@RequiredArgsConstructor
class TokenIssuer {

    private final JwtService jwtService;
    private final RefreshTokenRepository refreshTokens;
    private final AuthProperties properties;
    private final Clock clock;

    /** Nueva sesión (nueva familia de refresh tokens). */
    AuthResponse startSession(User user, String device) {
        return issue(user, UUID.randomUUID(), device);
    }

    /** Continúa una sesión existente (rotación dentro de la misma familia). */
    AuthResponse continueSession(User user, UUID familyId, String device) {
        return issue(user, familyId, device);
    }

    private AuthResponse issue(User user, UUID familyId, String device) {
        Instant now = clock.instant();
        String rawRefresh = SecureTokens.opaqueToken();
        refreshTokens.save(RefreshToken.issue(
                user,
                SecureTokens.sha256(rawRefresh),
                familyId,
                now,
                now.plus(properties.refreshTokenTtl()),
                device,
                ClientRequest.ipAddress()));
        return AuthResponse.bearer(jwtService.generateAccessToken(user), rawRefresh, jwtService.accessTokenTtlSeconds());
    }
}
