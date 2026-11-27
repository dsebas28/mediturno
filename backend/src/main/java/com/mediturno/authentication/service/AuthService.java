package com.mediturno.authentication.service;

import static com.mediturno.authentication.service.AuthAuditActions.ENTITY_USER;

import com.mediturno.authentication.dto.AuthResponse;
import com.mediturno.authentication.dto.LoginRequest;
import com.mediturno.authentication.dto.MeResponse;
import com.mediturno.authentication.dto.RegisterRequest;
import com.mediturno.authentication.entity.RefreshToken;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.audit.AuditService;
import com.mediturno.common.web.ClientRequest;
import com.mediturno.config.AuthProperties;
import com.mediturno.exceptions.ApiException;
import com.mediturno.exceptions.ConflictException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.patients.entity.Patient;
import com.mediturno.patients.repository.PatientRepository;
import com.mediturno.security.CurrentUser;
import com.mediturno.security.SecureTokens;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import com.mediturno.users.repository.RoleRepository;
import com.mediturno.users.repository.UserRepository;
import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Registro, inicio de sesión, renovación y cierre de sesión.
 *
 * <p>Decisiones de seguridad:</p>
 * <ul>
 *   <li>Mismo error para correo inexistente y contraseña incorrecta, y mismo costo de cómputo
 *       (se compara contra un hash ficticio) para no revelar qué correos están registrados.</li>
 *   <li>Bloqueo temporal tras N intentos fallidos.</li>
 *   <li>Refresh tokens de un solo uso: cada renovación revoca el anterior. Presentar uno ya
 *       usado indica robo y revoca toda la sesión (familia).</li>
 * </ul>
 */
@Slf4j
@Service
public class AuthService {

    private final UserRepository users;
    private final RoleRepository roles;
    private final PatientRepository patients;
    private final RefreshTokenRepository refreshTokens;
    private final TokenIssuer tokenIssuer;
    private final PasswordEncoder passwordEncoder;
    private final AuditService audit;
    private final AuthProperties properties;
    private final CurrentUser currentUser;
    private final Clock clock;

    /** Hash de referencia para igualar el tiempo de respuesta cuando el correo no existe. */
    private final String dummyHash;

    public AuthService(UserRepository users, RoleRepository roles, PatientRepository patients,
                       RefreshTokenRepository refreshTokens, TokenIssuer tokenIssuer,
                       PasswordEncoder passwordEncoder, AuditService audit, AuthProperties properties,
                       CurrentUser currentUser, Clock clock) {
        this.users = users;
        this.roles = roles;
        this.patients = patients;
        this.refreshTokens = refreshTokens;
        this.tokenIssuer = tokenIssuer;
        this.passwordEncoder = passwordEncoder;
        this.audit = audit;
        this.properties = properties;
        this.currentUser = currentUser;
        this.clock = clock;
        this.dummyHash = passwordEncoder.encode("mediturno-dummy-password");
    }

    // ------------------------------------------------------------------ registro

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String email = User.normalizeEmail(request.email());
        if (users.existsByEmail(email)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una cuenta registrada con ese correo.");
        }
        String document = request.documentNumber().trim().toUpperCase();
        if (patients.existsByDocumentTypeAndDocumentNumber(request.documentType(), document)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un paciente con ese documento.");
        }

        Instant now = clock.instant();
        User user = User.create(email, passwordEncoder.encode(request.password()), roles.getByName(RoleName.ROLE_PATIENT));
        user.acceptConsent(properties.consentVersion(), now);
        users.save(user);
        patients.save(Patient.register(user, request.firstName(), request.lastName(), request.documentType(),
                document, request.phone(), request.birthDate()));
        user.registerSuccessfulLogin(now);

        audit.recordFor(user.getId(), AuthAuditActions.USER_REGISTERED, ENTITY_USER, user.getId(),
                Map.of("consentVersion", properties.consentVersion()));
        return tokenIssuer.startSession(user, ClientRequest.device(null));
    }

    // ------------------------------------------------------------------ login

    /** {@code noRollbackFor}: el contador de intentos fallidos debe persistir aunque se lance el error. */
    @Transactional(noRollbackFor = ApiException.class)
    public AuthResponse login(LoginRequest request) {
        User user = users.findByEmail(User.normalizeEmail(request.email())).orElse(null);
        if (user == null) {
            passwordEncoder.matches(request.password(), dummyHash);
            audit.recordFor(null, AuthAuditActions.LOGIN_FAILED, ENTITY_USER, null, Map.of("reason", "UNKNOWN_ACCOUNT"));
            throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
        }

        Instant now = clock.instant();
        if (user.isTemporarilyLocked(now)) {
            audit.recordFor(user.getId(), AuthAuditActions.LOGIN_BLOCKED, ENTITY_USER, user.getId(), null);
            throw new ApiException(ErrorCode.ACCOUNT_LOCKED,
                    "La cuenta está bloqueada temporalmente por intentos fallidos. Intenta de nuevo más tarde.");
        }

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            boolean lockedNow = user.registerFailedLogin(properties.maxFailedAttempts(),
                    now.plus(properties.lockDuration()));
            audit.recordFor(user.getId(), AuthAuditActions.LOGIN_FAILED, ENTITY_USER, user.getId(),
                    Map.of("reason", "BAD_PASSWORD"));
            if (lockedNow) {
                audit.recordFor(user.getId(), AuthAuditActions.ACCOUNT_TEMPORARILY_LOCKED, ENTITY_USER, user.getId(),
                        Map.of("minutes", properties.lockDuration().toMinutes()));
                throw new ApiException(ErrorCode.ACCOUNT_LOCKED,
                        "Demasiados intentos fallidos. La cuenta quedó bloqueada por %d minutos."
                                .formatted(properties.lockDuration().toMinutes()));
            }
            throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
        }

        // Se verifica después de la contraseña para no revelar el estado de cuentas ajenas.
        if (!user.canLogin()) {
            audit.recordFor(user.getId(), AuthAuditActions.LOGIN_FAILED, ENTITY_USER, user.getId(),
                    Map.of("reason", "ACCOUNT_DISABLED"));
            throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
        }

        user.registerSuccessfulLogin(now);
        audit.recordFor(user.getId(), AuthAuditActions.LOGIN_SUCCESS, ENTITY_USER, user.getId(), null);
        return tokenIssuer.startSession(user, ClientRequest.device(request.deviceName()));
    }

    // ------------------------------------------------------------------ refresh

    /** {@code noRollbackFor}: la revocación por reutilización debe persistir aunque se responda 401. */
    @Transactional(noRollbackFor = ApiException.class)
    public AuthResponse refresh(String rawRefreshToken) {
        RefreshToken token = refreshTokens.findByTokenHashForUpdate(SecureTokens.sha256(rawRefreshToken))
                .orElseThrow(() -> new ApiException(ErrorCode.INVALID_TOKEN));
        Instant now = clock.instant();
        User user = token.getUser();

        if (token.isRevoked()) {
            // Token ya usado: alguien más lo tiene. Se cierra la sesión completa.
            refreshTokens.revokeFamily(token.getFamilyId(), now);
            audit.recordFor(user.getId(), AuthAuditActions.REFRESH_TOKEN_REUSE, ENTITY_USER, user.getId(),
                    Map.of("session", token.getFamilyId().toString()));
            log.warn("Reutilización de refresh token detectada; sesión revocada (usuario {})", user.getId());
            throw new ApiException(ErrorCode.INVALID_TOKEN);
        }
        if (token.isExpired(now)) {
            throw new ApiException(ErrorCode.INVALID_TOKEN);
        }
        if (!user.canLogin()) {
            refreshTokens.revokeFamily(token.getFamilyId(), now);
            throw new ApiException(ErrorCode.INVALID_TOKEN);
        }

        token.markUsedAndRevoke(now);
        return tokenIssuer.continueSession(user, token.getFamilyId(), token.getDeviceInfo());
    }

    // ------------------------------------------------------------------ logout

    /** Idempotente: un token desconocido o ya revocado no produce error. */
    @Transactional
    public void logout(String rawRefreshToken) {
        refreshTokens.findByTokenHash(SecureTokens.sha256(rawRefreshToken)).ifPresent(token -> {
            Long userId = token.getUser().getId();
            refreshTokens.revokeFamily(token.getFamilyId(), clock.instant());
            audit.recordFor(userId, AuthAuditActions.LOGOUT, ENTITY_USER, userId, null);
        });
    }

    // ------------------------------------------------------------------ me

    @Transactional(readOnly = true)
    public MeResponse me() {
        User user = users.findById(currentUser.require().id())
                .filter(User::canLogin)
                .orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
        return new MeResponse(
                user.getId(),
                user.getEmail(),
                user.roleNames().stream().map(Enum::name).sorted().toList(),
                user.getConsentVersion(),
                user.getConsentAcceptedAt());
    }
}
