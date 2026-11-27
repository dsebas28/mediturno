package com.mediturno.security;

import com.mediturno.config.AuthProperties;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import java.time.Clock;
import java.time.Instant;
import java.util.Date;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import javax.crypto.SecretKey;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

/**
 * Emite y valida access tokens JWT firmados con HMAC-SHA256.
 *
 * <p>Claims: {@code sub} (id de usuario), {@code email}, {@code roles}, {@code iss}, {@code iat},
 * {@code exp} y {@code jti}. No incluye datos personales ni clínicos.</p>
 */
@Slf4j
@Service
public class JwtService {

    static final String CLAIM_EMAIL = "email";
    static final String CLAIM_ROLES = "roles";

    private final SecretKey key;
    private final AuthProperties properties;
    private final Clock clock;

    public JwtService(AuthProperties properties, Clock clock) {
        byte[] secret = Decoders.BASE64.decode(properties.jwtSecret());
        if (secret.length < 32) {
            throw new IllegalStateException("JWT_SECRET debe tener al menos 256 bits (32 bytes en Base64)");
        }
        this.key = Keys.hmacShaKeyFor(secret);
        this.properties = properties;
        this.clock = clock;
    }

    public String generateAccessToken(User user) {
        Instant now = clock.instant();
        List<String> roles = user.roleNames().stream().map(Enum::name).sorted().toList();
        return Jwts.builder()
                .id(UUID.randomUUID().toString())
                .issuer(properties.issuer())
                .subject(String.valueOf(user.getId()))
                .claim(CLAIM_EMAIL, user.getEmail())
                .claim(CLAIM_ROLES, roles)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(properties.accessTokenTtl())))
                .signWith(key, Jwts.SIG.HS256)
                .compact();
    }

    public long accessTokenTtlSeconds() {
        return properties.accessTokenTtl().toSeconds();
    }

    /**
     * Valida firma, emisor y expiración.
     *
     * @return el usuario autenticado, o vacío si el token es inválido por cualquier motivo
     */
    public Optional<AuthenticatedUser> parse(String token) {
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(key)
                    .requireIssuer(properties.issuer())
                    .clock(() -> Date.from(clock.instant()))
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
            Long userId = Long.valueOf(claims.getSubject());
            String email = claims.get(CLAIM_EMAIL, String.class);
            return Optional.of(new AuthenticatedUser(userId, email, roles(claims)));
        } catch (JwtException | IllegalArgumentException e) {
            log.debug("Access token rechazado: {}", e.getClass().getSimpleName());
            return Optional.empty();
        }
    }

    private static Set<String> roles(Claims claims) {
        Object raw = claims.get(CLAIM_ROLES);
        if (!(raw instanceof List<?> list)) {
            return Set.of();
        }
        Set<String> valid = Set.of(RoleName.ROLE_PATIENT.name(), RoleName.ROLE_DOCTOR.name(),
                RoleName.ROLE_ADMIN.name());
        return list.stream()
                .filter(String.class::isInstance)
                .map(String.class::cast)
                .filter(valid::contains)
                .collect(Collectors.toUnmodifiableSet());
    }
}
