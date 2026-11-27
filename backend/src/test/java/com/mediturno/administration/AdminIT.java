package com.mediturno.administration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mediturno.support.IntegrationTest;
import com.mediturno.support.TestUsers;
import com.mediturno.support.TestUsers.TestAccount;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

/** Panel administrativo: indicadores, cuentas, médicos, pacientes, especialidades y citas. */
@IntegrationTest
@Import(TestUsers.class)
class AdminIT {

    @Autowired private MockMvc mvc;
    @Autowired private ObjectMapper json;
    @Autowired private TestUsers users;
    @Autowired private JdbcTemplate jdbc;

    private TestAccount admin;
    private long cardiology;

    @BeforeEach
    void setUp() throws Exception {
        admin = users.admin();
        cardiology = jdbc.queryForObject("SELECT id FROM specialties WHERE name = 'Cardiología'", Long.class);
    }

    // ------------------------------------------------------------------ acceso

    @Test
    void soloElAdministradorEntraAlPanel() throws Exception {
        TestAccount patient = users.patient();
        TestAccount doctor = users.doctor("Panel", "Prohibido", "Cardiología");
        mvc.perform(get("/api/v1/admin/dashboard")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/admin/dashboard").header("Authorization", patient.bearer()))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/admin/users").header("Authorization", doctor.bearer()))
                .andExpect(status().isForbidden());
    }

    @Test
    void elDashboardEntregaTotalesYSeisMeses() throws Exception {
        mvc.perform(get("/api/v1/admin/dashboard").header("Authorization", admin.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totals.specialties").value(greaterThanOrEqualTo(1)))
                .andExpect(jsonPath("$.monthly.length()").value(6))
                .andExpect(jsonPath("$.monthly[5].label").isString())
                .andExpect(jsonPath("$.appointmentsByStatus.PENDING").isNumber())
                .andExpect(jsonPath("$.appointmentsByStatus.NO_SHOW").isNumber());
    }

    // ------------------------------------------------------------------ usuarios

    @Test
    void desactivarUnaCuentaCierraSusSesionesYBloqueaElLogin() throws Exception {
        TestAccount patient = users.patient();
        mvc.perform(get("/api/v1/admin/users").param("q", patient.email()).header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$.content[0].displayName").value("Paciente Prueba"))
                .andExpect(jsonPath("$.content[0].roles[0]").value("ROLE_PATIENT"));

        send(patch("/api/v1/admin/users/{id}/status", patient.userId()), Map.of("enabled", false))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.enabled").value(false));

        assertThat(jdbc.queryForObject("""
                SELECT count(*) FROM refresh_tokens WHERE user_id = ? AND revoked_at IS NULL""",
                Integer.class, patient.userId())).isZero();
        mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsString(Map.of("email", patient.email(), "password", TestUsers.PASSWORD))))
                .andExpect(status().is4xxClientError());

        assertThat(audit("USER_DISABLED", patient.userId())).isEqualTo(1);
    }

    @Test
    void unAdministradorNoPuedeDesactivarseNiQuitarseElRol() throws Exception {
        send(patch("/api/v1/admin/users/{id}/status", admin.userId()), Map.of("enabled", false))
                .andExpect(status().isUnprocessableEntity());
        send(put("/api/v1/admin/users/{id}/roles", admin.userId()), Map.of("roles", new String[] {"ROLE_PATIENT"}))
                .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void unRolDeMedicoExigeElPerfilProfesional() throws Exception {
        TestAccount patient = users.patient();
        send(put("/api/v1/admin/users/{id}/roles", patient.userId()),
                Map.of("roles", new String[] {"ROLE_PATIENT", "ROLE_DOCTOR"}))
                .andExpect(status().isUnprocessableEntity());
        send(put("/api/v1/admin/users/{id}/roles", patient.userId()),
                Map.of("roles", new String[] {"ROLE_PATIENT", "ROLE_ADMIN"}))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.roles.length()").value(2));
    }

    @Test
    void desbloqueaUnaCuentaBloqueadaPorIntentos() throws Exception {
        TestAccount patient = users.patient();
        jdbc.update("UPDATE users SET failed_login_attempts = 5, locked_until = now() + interval '15 minutes' WHERE id = ?",
                patient.userId());
        mvc.perform(get("/api/v1/admin/users").param("q", patient.email()).header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$.content[0].temporarilyLocked").value(true));

        send(patch("/api/v1/admin/users/{id}/unlock", patient.userId()), Map.of())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.temporarilyLocked").value(false));
    }

    // ------------------------------------------------------------------ médicos

    @Test
    void creaUnMedicoQuePuedeIniciarSesionYLuegoLoDesactiva() throws Exception {
        String email = "nuevo-" + UUID.randomUUID().toString().substring(0, 8) + "@test.dev";
        String license = "RM-" + UUID.randomUUID().toString().substring(0, 6);
        JsonNode created = body(send(post("/api/v1/admin/doctors"), Map.of(
                "email", email, "password", TestUsers.PASSWORD, "firstName", "Laura", "lastName", "Ficticia",
                "licenseNumber", license, "phone", "3001112233", "bio", "Perfil de prueba",
                "consultationMinutes", 30, "specialtyIds", new long[] {cardiology}))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.specialties[0].name").value("Cardiología")));
        long id = created.get("id").asLong();

        String token = body(mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsString(Map.of("email", email, "password", TestUsers.PASSWORD))))
                .andExpect(status().isOk())).get("accessToken").asText();
        mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + token))
                .andExpect(jsonPath("$.roles", hasItem("ROLE_DOCTOR")));

        // Registro duplicado (sin importar mayúsculas) → 409.
        send(post("/api/v1/admin/doctors"), Map.of(
                "email", "otro-" + email, "password", TestUsers.PASSWORD, "firstName", "X", "lastName", "Y",
                "licenseNumber", license.toLowerCase(), "consultationMinutes", 30, "specialtyIds", new long[] {cardiology}))
                .andExpect(status().isConflict());

        send(put("/api/v1/admin/doctors/{id}", id), Map.of(
                "firstName", "Laura", "lastName", "Ficticia", "licenseNumber", license, "phone", "",
                "bio", "", "consultationMinutes", 40, "specialtyIds", new long[] {cardiology}, "active", false))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.active").value(false))
                .andExpect(jsonPath("$.consultationMinutes").value(40));

        // El catálogo público ya no lo muestra; el administrativo sí.
        mvc.perform(get("/api/v1/doctors/{id}", id).header("Authorization", admin.bearer()))
                .andExpect(status().isNotFound());
        mvc.perform(get("/api/v1/admin/doctors/{id}", id).header("Authorization", admin.bearer()))
                .andExpect(status().isOk());
        assertThat(audit("DOCTOR_CREATED", id)).isEqualTo(1);
    }

    // ------------------------------------------------------------------ pacientes

    @Test
    void registraUnPacienteConAutorizacionYCorrigeSuDocumento() throws Exception {
        String email = "alta-" + UUID.randomUUID().toString().substring(0, 8) + "@test.dev";
        String doc = String.valueOf(System.nanoTime() % 1_000_000_000L);
        Map<String, Object> request = new java.util.HashMap<>(Map.of(
                "email", email, "password", TestUsers.PASSWORD, "firstName", "Pedro", "lastName", "Ficticio",
                "documentType", "CC", "documentNumber", doc, "consentObtained", false));

        send(post("/api/v1/admin/patients"), request).andExpect(status().isBadRequest());

        request.put("consentObtained", true);
        long id = body(send(post("/api/v1/admin/patients"), request).andExpect(status().isCreated())).get("id").asLong();
        assertThat(jdbc.queryForObject("""
                SELECT consent_accepted_at IS NOT NULL FROM users u JOIN patients p ON p.user_id = u.id WHERE p.id = ?""",
                Boolean.class, id)).isTrue();

        send(put("/api/v1/admin/patients/{id}", id), Map.of(
                "firstName", "Pedro", "lastName", "Ficticio", "documentType", "TI", "documentNumber", doc + "9",
                "phone", "", "eps", "EPS Ficticia", "enabled", true))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.documentType").value("TI"))
                .andExpect(jsonPath("$.eps").value("EPS Ficticia"));

        mvc.perform(get("/api/v1/admin/patients").param("q", doc + "9").header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$.content.length()").value(1));
    }

    // ------------------------------------------------------------------ especialidades

    @Test
    void gestionaEspecialidadesSinDuplicados() throws Exception {
        String name = "Especialidad " + UUID.randomUUID().toString().substring(0, 6);
        long id = body(send(post("/api/v1/admin/specialties"),
                Map.of("name", name, "description", "Prueba", "icon", "medical_services", "active", true))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.doctorCount").value(0))).get("id").asLong();

        send(post("/api/v1/admin/specialties"), Map.of("name", name.toUpperCase(), "active", true))
                .andExpect(status().isConflict());

        send(put("/api/v1/admin/specialties/{id}", id), Map.of("name", name, "description", "", "icon", "", "active", false))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.active").value(false));

        mvc.perform(get("/api/v1/specialties").header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$[?(@.id == %d)]".formatted(id)).isEmpty());
        mvc.perform(get("/api/v1/admin/specialties").header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$[?(@.id == %d)].active".formatted(id)).value(false));
    }

    // ------------------------------------------------------------------ citas

    @Test
    void buscaCitasPorPacienteYEstado() throws Exception {
        TestAccount doctor = users.doctor("Agenda", "Admin", "Cardiología");
        TestAccount patient = users.patient();
        jdbc.update("""
                INSERT INTO appointments (patient_id, doctor_id, specialty_id, start_at, end_at, status, reason)
                VALUES (?, ?, ?, now() + interval '3 days', now() + interval '3 days 30 minutes', 'PENDING', 'Control')""",
                patient.profileId(), doctor.profileId(), cardiology);
        String document = jdbc.queryForObject("SELECT document_number FROM patients WHERE id = ?", String.class,
                patient.profileId());

        mvc.perform(get("/api/v1/admin/appointments").param("q", document).param("status", "PENDING")
                        .header("Authorization", admin.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].doctor.id").value(doctor.profileId()));
        mvc.perform(get("/api/v1/admin/appointments").param("q", document).param("status", "CANCELLED")
                        .header("Authorization", admin.bearer()))
                .andExpect(jsonPath("$.content.length()").value(0));
    }

    // ------------------------------------------------------------------ helpers

    private org.springframework.test.web.servlet.ResultActions send(MockHttpServletRequestBuilder request, Object body)
            throws Exception {
        return mvc.perform(request.header("Authorization", admin.bearer())
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
    }

    private JsonNode body(org.springframework.test.web.servlet.ResultActions result) throws Exception {
        return json.readTree(result.andReturn().getResponse().getContentAsString());
    }

    private int audit(String action, long entityId) {
        return jdbc.queryForObject("SELECT count(*) FROM audit_logs WHERE action = ? AND entity_id = ?",
                Integer.class, action, entityId);
    }
}
