package com.mediturno.authentication.service;

import static com.mediturno.authentication.service.AuthAuditActions.ENTITY_USER;

import com.mediturno.authentication.entity.PasswordResetToken;
import com.mediturno.authentication.repository.PasswordResetTokenRepository;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.audit.AuditService;
import com.mediturno.common.mail.MailService;
import com.mediturno.config.AuthProperties;
import com.mediturno.exceptions.ApiException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.security.SecureTokens;
import com.mediturno.users.entity.User;
import com.mediturno.users.repository.UserRepository;
import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * Recuperación de contraseña con código de un solo uso enviado por correo.
 *
 * <ul>
 *   <li>La solicitud responde igual exista o no el correo (no permite enumerar cuentas).</li>
 *   <li>Solo el último código solicitado es válido; vence según {@code app.auth.password-reset-ttl}.</li>
 *   <li>Al restablecer se cierran todas las sesiones activas del usuario.</li>
 * </ul>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PasswordResetService {

    private final UserRepository users;
    private final PasswordResetTokenRepository resetTokens;
    private final RefreshTokenRepository refreshTokens;
    private final PasswordEncoder passwordEncoder;
    private final MailService mailService;
    private final AuditService audit;
    private final AuthProperties properties;
    private final Clock clock;

    @Transactional
    public void requestReset(String email) {
        User user = users.findByEmail(User.normalizeEmail(email)).filter(User::canLogin).orElse(null);
        if (user == null) {
            log.debug("Solicitud de recuperación para una cuenta inexistente o inactiva");
            return;
        }
        Instant now = clock.instant();
        resetTokens.invalidatePending(user.getId(), now);
        String code = SecureTokens.resetCode();
        resetTokens.save(PasswordResetToken.issue(user, SecureTokens.sha256(SecureTokens.normalizeCode(code)),
                now, now.plus(properties.passwordResetTtl())));
        audit.recordFor(user.getId(), AuthAuditActions.PASSWORD_RESET_REQUESTED, ENTITY_USER, user.getId(), null);

        // El correo se envía solo si la transacción se confirma (y de forma asíncrona).
        String recipient = user.getEmail();
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                mailService.sendPasswordResetCode(recipient, code, properties.passwordResetTtl());
            }
        });
    }

    @Transactional
    public void resetPassword(String code, String newPassword) {
        Instant now = clock.instant();
        PasswordResetToken token = resetTokens
                .findByTokenHashForUpdate(SecureTokens.sha256(SecureTokens.normalizeCode(code)))
                .filter(t -> t.isUsable(now))
                .orElseThrow(() -> new ApiException(ErrorCode.INVALID_RESET_CODE));

        User user = token.getUser();
        token.markUsed(now);
        user.changePassword(passwordEncoder.encode(newPassword));
        refreshTokens.revokeAllForUser(user.getId(), now);
        audit.recordFor(user.getId(), AuthAuditActions.PASSWORD_RESET_COMPLETED, ENTITY_USER, user.getId(), null);
    }
}
