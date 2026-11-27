package com.mediturno.support;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

/**
 * Crea usuarios ficticios para pruebas de integración y obtiene su access token por la API real.
 * Se registra con {@code @Import(TestUsers.class)}.
 */
@Component
public class TestUsers {

    public static final String PASSWORD = "Segura2026";

    private final JdbcTemplate jdbc;
    private final PasswordEncoder passwordEncoder;
    private final MockMvc mvc;
    private final ObjectMapper json;

    public TestUsers(JdbcTemplate jdbc, PasswordEncoder passwordEncoder, MockMvc mvc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.passwordEncoder = passwordEncoder;
        this.mvc = mvc;
        this.json = json;
    }

    public record TestAccount(long userId, long profileId, String email, String token) {
        public String bearer() {
            return "Bearer " + token;
        }
    }

    /** Médico activo con las especialidades indicadas (por nombre). */
    public TestAccount doctor(String firstName, String lastName, String... specialties) throws Exception {
        String email = unique("doc");
        long userId = insertUser(email, "ROLE_DOCTOR");
        long doctorId = jdbc.queryForObject("""
                INSERT INTO doctors (user_id, first_name, last_name, license_number, phone, bio)
                VALUES (?, ?, ?, ?, '3009998877', 'Perfil ficticio de prueba') RETURNING id""",
                Long.class, userId, firstName, lastName, "RM-T-" + UUID.randomUUID().toString().substring(0, 8));
        for (String specialty : specialties) {
            jdbc.update("""
                    INSERT INTO doctor_specialties (doctor_id, specialty_id)
                    SELECT ?, id FROM specialties WHERE name = ?""", doctorId, specialty);
        }
        return new TestAccount(userId, doctorId, email, login(email));
    }

    public TestAccount patient() throws Exception {
        String email = unique("pac");
        long userId = insertUser(email, "ROLE_PATIENT");
        long patientId = jdbc.queryForObject("""
                INSERT INTO patients (user_id, first_name, last_name, document_type, document_number)
                VALUES (?, 'Paciente', 'Prueba', 'CC', ?) RETURNING id""",
                Long.class, userId, String.valueOf(Math.abs(UUID.randomUUID().getMostSignificantBits()) % 1_000_000_000L));
        return new TestAccount(userId, patientId, email, login(email));
    }

    public TestAccount admin() throws Exception {
        String email = unique("adm");
        long userId = insertUser(email, "ROLE_ADMIN");
        return new TestAccount(userId, 0, email, login(email));
    }

    /** Nuevo access token (p. ej. tras adelantar el reloj de la prueba más allá de su vigencia). */
    public TestAccount reauth(TestAccount account) throws Exception {
        return new TestAccount(account.userId(), account.profileId(), account.email(), login(account.email()));
    }

    private long insertUser(String email, String role) {
        long userId = jdbc.queryForObject(
                "INSERT INTO users (email, password_hash) VALUES (?, ?) RETURNING id",
                Long.class, email, passwordEncoder.encode(PASSWORD));
        jdbc.update("INSERT INTO user_roles (user_id, role_id) SELECT ?, id FROM roles WHERE name = ?", userId, role);
        return userId;
    }

    private String login(String email) throws Exception {
        String body = mvc.perform(MockMvcRequestBuilders.post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsString(Map.of("email", email, "password", PASSWORD))))
                .andReturn().getResponse().getContentAsString();
        return json.readTree(body).get("accessToken").asText();
    }

    private static String unique(String prefix) {
        return prefix + "-" + UUID.randomUUID().toString().substring(0, 8) + "@test.dev";
    }
}
