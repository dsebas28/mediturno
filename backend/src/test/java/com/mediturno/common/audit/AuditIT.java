package com.mediturno.common.audit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.mediturno.security.AuthenticatedUser;
import com.mediturno.support.IntegrationTest;
import java.util.List;
import java.util.Set;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;

/**
 * Verifica el aspecto de auditoría contra la base real: se registra la acción, la entidad
 * (resuelta por SpEL) y el usuario autenticado; las operaciones fallidas no se registran.
 */
@IntegrationTest
@Transactional
@Import(AuditIT.AuditedTestConfig.class)
class AuditIT {

    @Autowired
    private AuditedTestService service;

    @Autowired
    private AuditLogRepository repository;

    @Autowired
    private JdbcTemplate jdbc;

    @AfterEach
    void clearSecurity() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void successfulOperationIsAuditedWithAuthenticatedUser() {
        long userId = jdbc.queryForObject(
                "INSERT INTO users (email, password_hash) VALUES ('audit@test.local', 'x') RETURNING id", Long.class);
        AuthenticatedUser principal = new AuthenticatedUser(userId, "audit@test.local", Set.of("ROLE_ADMIN"));
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(principal, null, List.of()));

        service.create(77L);

        List<AuditLog> logs = repository.findByEntityTypeAndEntityIdOrderByCreatedAtDesc("Sample", 77L);
        assertThat(logs).singleElement().satisfies(log -> {
            assertThat(log.getAction()).isEqualTo("SAMPLE_CREATED");
            assertThat(log.getUserId()).isEqualTo(userId);
            assertThat(log.getCreatedAt()).isNotNull();
        });
    }

    @Test
    void entityIdCanComeFromMethodParameter() {
        service.cancel(15L);

        assertThat(repository.findByEntityTypeAndEntityIdOrderByCreatedAtDesc("Sample", 15L))
                .singleElement()
                .satisfies(log -> assertThat(log.getUserId()).isNull());
    }

    @Test
    void failedOperationIsNotAudited() {
        assertThatThrownBy(() -> service.fail(99L)).isInstanceOf(IllegalStateException.class);

        assertThat(repository.findByEntityTypeAndEntityIdOrderByCreatedAtDesc("Sample", 99L)).isEmpty();
    }

    @Test
    void detailsAreStoredAsJson() {
        service.recordWithDetails(5L);

        String json = jdbc.queryForObject(
                "SELECT details::text FROM audit_logs WHERE entity_type = 'Sample' AND entity_id = 5", String.class);
        assertThat(json).contains("\"motivo\"").contains("prueba");
    }

    // ------------------------------------------------------------------ servicio de prueba

    record SampleResult(Long id) {
    }

    static class AuditedTestService {

        private final AuditService auditService;

        AuditedTestService(AuditService auditService) {
            this.auditService = auditService;
        }

        @Audited(action = "SAMPLE_CREATED", entityType = "Sample", entityId = "#result.id()")
        public SampleResult create(Long id) {
            return new SampleResult(id);
        }

        @Audited(action = "SAMPLE_CANCELLED", entityType = "Sample", entityId = "#sampleId")
        public void cancel(Long sampleId) {
        }

        @Audited(action = "SAMPLE_FAILED", entityType = "Sample", entityId = "#id")
        public void fail(Long id) {
            throw new IllegalStateException("falla simulada");
        }

        public void recordWithDetails(Long id) {
            auditService.record("SAMPLE_DETAILS", "Sample", id, java.util.Map.of("motivo", "prueba"));
        }
    }

    @TestConfiguration
    static class AuditedTestConfig {

        @Bean
        AuditedTestService auditedTestService(AuditService auditService) {
            return new AuditedTestService(auditService);
        }
    }
}
