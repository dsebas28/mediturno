package com.mediturno.authentication.service;

import static com.mediturno.authentication.service.AuthAuditActions.ENTITY_USER;

import com.mediturno.authentication.dto.PasswordPolicy;
import com.mediturno.common.audit.AuditService;
import com.mediturno.config.AppProperties;
import com.mediturno.config.AuthProperties;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import com.mediturno.users.repository.RoleRepository;
import com.mediturno.users.repository.UserRepository;
import java.time.Clock;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Crea el primer administrador a partir de {@code BOOTSTRAP_ADMIN_EMAIL} y
 * {@code BOOTSTRAP_ADMIN_PASSWORD}, solo si todavía no existe ningún ADMIN.
 *
 * <p>Así ninguna migración contiene credenciales y producción arranca con un admin controlado.
 * Tras el primer arranque esas variables pueden (y deben) eliminarse.</p>
 */
@Slf4j
@Component
@RequiredArgsConstructor
class AdminBootstrap implements ApplicationRunner {

    private final AppProperties appProperties;
    private final AuthProperties authProperties;
    private final UserRepository users;
    private final RoleRepository roles;
    private final PasswordEncoder passwordEncoder;
    private final AuditService audit;
    private final Clock clock;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        AppProperties.BootstrapAdmin config = appProperties.bootstrapAdmin();
        if (!config.isConfigured() || users.existsByRole(RoleName.ROLE_ADMIN)) {
            return;
        }
        if (!PasswordPolicy.isValid(config.password())) {
            log.error("BOOTSTRAP_ADMIN_PASSWORD no cumple la política de contraseñas; no se creó el administrador");
            return;
        }
        if (users.existsByEmail(config.email())) {
            log.error("BOOTSTRAP_ADMIN_EMAIL ya pertenece a otra cuenta; no se creó el administrador");
            return;
        }
        User admin = User.create(config.email(), passwordEncoder.encode(config.password()),
                roles.getByName(RoleName.ROLE_ADMIN));
        admin.acceptConsent(authProperties.consentVersion(), clock.instant());
        users.save(admin);
        audit.recordFor(admin.getId(), AuthAuditActions.ADMIN_BOOTSTRAPPED, ENTITY_USER, admin.getId(), null);
        log.info("Administrador inicial creado (id {})", admin.getId());
    }
}
