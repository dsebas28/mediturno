package com.mediturno.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.mediturno.config.AuthProperties;
import com.mediturno.support.MutableClock;
import com.mediturno.users.entity.Role;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import java.lang.reflect.Field;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class JwtServiceTest {

    private static final String SECRET = "ufh2zur+7D/R4WpzbQWw6DQmJvTsqL6yYos4ntpisL5hRk3LwYOHoMuu2pH886v6";

    private MutableClock clock;
    private JwtService jwtService;

    @BeforeEach
    void setUp() {
        clock = new MutableClock(Instant.parse("2030-01-01T12:00:00Z"));
        jwtService = new JwtService(properties(SECRET), clock);
    }

    @Test
    void generatedTokenRoundTripsIdentityAndRoles() throws Exception {
        String token = jwtService.generateAccessToken(user(42L, "ana@test.dev", RoleName.ROLE_DOCTOR));

        AuthenticatedUser parsed = jwtService.parse(token).orElseThrow();

        assertThat(parsed.id()).isEqualTo(42L);
        assertThat(parsed.email()).isEqualTo("ana@test.dev");
        assertThat(parsed.roles()).containsExactly("ROLE_DOCTOR");
        assertThat(jwtService.accessTokenTtlSeconds()).isEqualTo(900);
    }

    @Test
    void expiredTokenIsRejected() throws Exception {
        String token = jwtService.generateAccessToken(user(1L, "a@test.dev", RoleName.ROLE_PATIENT));

        clock.advance(Duration.ofMinutes(16));

        assertThat(jwtService.parse(token)).isEmpty();
    }

    @Test
    void tamperedTokenIsRejected() throws Exception {
        String token = jwtService.generateAccessToken(user(1L, "a@test.dev", RoleName.ROLE_PATIENT));
        String[] parts = token.split("\\.");
        // Payload alterado para escalar a ADMIN: la firma deja de coincidir
        String forgedPayload = java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(
                "{\"sub\":\"1\",\"roles\":[\"ROLE_ADMIN\"],\"iss\":\"mediturno\"}".getBytes());

        assertThat(jwtService.parse(parts[0] + "." + forgedPayload + "." + parts[2])).isEmpty();
    }

    @Test
    void tokenSignedWithAnotherKeyIsRejected() {
        String other = Jwts.builder().issuer("mediturno").subject("1")
                .expiration(Date.from(clock.instant().plusSeconds(60)))
                .signWith(Keys.hmacShaKeyFor(Decoders.BASE64.decode(
                        "rqGSYSONxlDB5TIA0A5dy4xIE7o3xXyjoehfmPdr8AsZzYRdvFfLUopQCKCvW6A8")))
                .compact();

        assertThat(jwtService.parse(other)).isEmpty();
    }

    @Test
    void unknownRolesInTokenAreIgnored() {
        String token = Jwts.builder().issuer("mediturno").subject("5").claim("email", "x@test.dev")
                .claim("roles", List.of("ROLE_PATIENT", "ROLE_SUPERUSER"))
                .expiration(Date.from(clock.instant().plusSeconds(60)))
                .signWith(Keys.hmacShaKeyFor(Decoders.BASE64.decode(SECRET)))
                .compact();

        assertThat(jwtService.parse(token).orElseThrow().roles()).containsExactly("ROLE_PATIENT");
    }

    @Test
    void garbageIsRejectedWithoutException() {
        assertThat(jwtService.parse("no-es-un-jwt")).isEmpty();
        assertThat(jwtService.parse("")).isEmpty();
    }

    @Test
    void shortSecretFailsFast() {
        assertThatThrownBy(() -> new JwtService(properties("c2hvcnQ="), clock))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("256 bits");
    }

    // ------------------------------------------------------------------ helpers

    private static AuthProperties properties(String secret) {
        return new AuthProperties(secret, "mediturno", Duration.ofMinutes(15), Duration.ofDays(7), 5,
                Duration.ofMinutes(15), Duration.ofMinutes(30), "1.0");
    }

    private static User user(Long id, String email, RoleName roleName) throws Exception {
        Role role = instantiate(Role.class);
        setField(role, Role.class, "name", roleName);
        User user = User.create(email, "hash", role);
        setField(user, com.mediturno.common.entity.BaseEntity.class, "id", id);
        return user;
    }

    private static <T> T instantiate(Class<T> type) throws Exception {
        var constructor = type.getDeclaredConstructor();
        constructor.setAccessible(true);
        return constructor.newInstance();
    }

    private static void setField(Object target, Class<?> owner, String name, Object value) throws Exception {
        Field field = owner.getDeclaredField(name);
        field.setAccessible(true);
        field.set(target, value);
    }
}
