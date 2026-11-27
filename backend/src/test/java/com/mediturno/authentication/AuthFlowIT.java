package com.mediturno.authentication;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.after;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mediturno.support.IntegrationTest;
import com.mediturno.support.MutableClock;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

/**
 * Flujo completo de autenticación contra PostgreSQL real: registro, login, bloqueo,
 * rotación y reutilización de refresh tokens, logout, recuperación de contraseña,
 * control de sesiones y autorización por rol.
 */
@IntegrationTest
@Import(AuthFlowIT.ClockConfig.class)
class AuthFlowIT {

    private static final String PASSWORD = "Segura2026";

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper json;

    @Autowired
    private MutableClock clock;

    @Autowired
    private JdbcTemplate jdbc;

    @MockitoBean
    private JavaMailSender mailSender;

    @BeforeEach
    void resetClock() {
        clock.reset();
    }

    // =============================================================== registro

    @Nested
    class Registro {

        @Test
        void creaPacienteYDevuelveTokens() throws Exception {
            String email = uniqueEmail();

            JsonNode tokens = body(register(email, uniqueDocument()).andExpect(status().isCreated()));

            assertThat(tokens.get("tokenType").asText()).isEqualTo("Bearer");
            assertThat(tokens.get("expiresIn").asLong()).isEqualTo(900);
            assertThat(tokens.get("refreshToken").asText()).hasSize(43);

            mvc.perform(get("/api/v1/auth/me").header("Authorization", bearer(tokens)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.email").value(email))
                    .andExpect(jsonPath("$.roles[0]").value("ROLE_PATIENT"))
                    .andExpect(jsonPath("$.consentVersion").value("1.0"));

            assertThat(jdbc.queryForObject("""
                    SELECT count(*) FROM patients p JOIN users u ON u.id = p.user_id WHERE u.email = ?""",
                    Integer.class, email)).isEqualTo(1);
        }

        @Test
        void guardaElHashBcryptYNuncaLaContrasenaEnClaro() throws Exception {
            String email = uniqueEmail();
            register(email, uniqueDocument()).andExpect(status().isCreated());

            String hash = jdbc.queryForObject("SELECT password_hash FROM users WHERE email = ?", String.class, email);
            assertThat(hash).startsWith("$2a$12$").doesNotContain(PASSWORD);
        }

        @Test
        void correoDuplicadoSinImportarMayusculasDa409() throws Exception {
            String email = uniqueEmail();
            register(email, uniqueDocument()).andExpect(status().isCreated());

            register(email.toUpperCase(), uniqueDocument())
                    .andExpect(status().isConflict())
                    .andExpect(jsonPath("$.code").value("DUPLICATE_RESOURCE"))
                    .andExpect(jsonPath("$.detail").value("Ya existe una cuenta registrada con ese correo."));
        }

        @Test
        void documentoDuplicadoDa409() throws Exception {
            String document = uniqueDocument();
            register(uniqueEmail(), document).andExpect(status().isCreated());

            register(uniqueEmail(), document)
                    .andExpect(status().isConflict())
                    .andExpect(jsonPath("$.detail").value("Ya existe un paciente con ese documento."));
        }

        @Test
        void validaPoliticaDeContrasenaYConsentimiento() throws Exception {
            Map<String, Object> request = registerBody(uniqueEmail(), uniqueDocument());
            request.put("password", "debil");
            request.put("acceptPrivacyPolicy", false);

            mvc.perform(post("/api/v1/auth/register").contentType(MediaType.APPLICATION_JSON)
                            .content(json.writeValueAsString(request)))
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
                    .andExpect(jsonPath("$.errors[?(@.field == 'password')]").exists())
                    .andExpect(jsonPath("$.errors[?(@.field == 'acceptPrivacyPolicy')]").exists());
        }
    }

    // =============================================================== login

    @Nested
    class Login {

        @Test
        void credencialesCorrectasDevuelvenTokens() throws Exception {
            String email = registered();

            login(email, PASSWORD).andExpect(status().isOk()).andExpect(jsonPath("$.accessToken").isNotEmpty());
        }

        @Test
        void contrasenaIncorrectaYCorreoInexistenteResponderIgual() throws Exception {
            String email = registered();

            String wrongPassword = login(email, "Incorrecta1").andExpect(status().isUnauthorized())
                    .andReturn().getResponse().getContentAsString();
            String unknownEmail = login(uniqueEmail(), "Incorrecta1").andExpect(status().isUnauthorized())
                    .andReturn().getResponse().getContentAsString();

            assertThat(json.readTree(wrongPassword).get("code").asText()).isEqualTo("INVALID_CREDENTIALS");
            assertThat(json.readTree(wrongPassword).get("detail"))
                    .isEqualTo(json.readTree(unknownEmail).get("detail"));
        }

        @Test
        void cincoIntentosFallidosBloqueanLaCuentaQuinceMinutos() throws Exception {
            String email = registered();
            for (int i = 0; i < 4; i++) {
                login(email, "Incorrecta1").andExpect(status().isUnauthorized());
            }
            login(email, "Incorrecta1")
                    .andExpect(status().isForbidden())
                    .andExpect(jsonPath("$.code").value("ACCOUNT_LOCKED"));

            // Bloqueada incluso con la contraseña correcta
            login(email, PASSWORD).andExpect(status().isForbidden());

            clock.advance(Duration.ofMinutes(16));
            login(email, PASSWORD).andExpect(status().isOk());

            assertThat(jdbc.queryForObject("""
                    SELECT count(*) FROM audit_logs a JOIN users u ON u.id = a.user_id
                    WHERE u.email = ? AND a.action = 'ACCOUNT_TEMPORARILY_LOCKED'""", Integer.class, email))
                    .isEqualTo(1);
        }

        @Test
        void loginExitosoReiniciaElContadorDeFallos() throws Exception {
            String email = registered();
            for (int i = 0; i < 4; i++) {
                login(email, "Incorrecta1").andExpect(status().isUnauthorized());
            }
            login(email, PASSWORD).andExpect(status().isOk());

            // Tras el éxito, cuatro fallos más no deberían bloquear
            for (int i = 0; i < 4; i++) {
                login(email, "Incorrecta1").andExpect(status().isUnauthorized());
            }
            login(email, PASSWORD).andExpect(status().isOk());
        }
    }

    // =============================================================== tokens

    @Nested
    class Tokens {

        @Test
        void refreshRotaLosTokens() throws Exception {
            JsonNode first = body(login(registered(), PASSWORD));

            JsonNode second = body(refresh(first.get("refreshToken").asText()).andExpect(status().isOk()));

            assertThat(second.get("refreshToken").asText()).isNotEqualTo(first.get("refreshToken").asText());
            mvc.perform(get("/api/v1/auth/me").header("Authorization", bearer(second)))
                    .andExpect(status().isOk());
        }

        @Test
        void reutilizarUnRefreshTokenRevocaTodaLaSesion() throws Exception {
            JsonNode first = body(login(registered(), PASSWORD));
            String stolen = first.get("refreshToken").asText();
            JsonNode legit = body(refresh(stolen).andExpect(status().isOk()));

            // El atacante reutiliza el token viejo
            refresh(stolen).andExpect(status().isUnauthorized()).andExpect(jsonPath("$.code").value("INVALID_TOKEN"));

            // ...y la sesión legítima también queda cerrada
            refresh(legit.get("refreshToken").asText()).andExpect(status().isUnauthorized());
        }

        @Test
        void refreshVencidoEsRechazado() throws Exception {
            JsonNode tokens = body(login(registered(), PASSWORD));

            clock.advance(Duration.ofDays(8));

            refresh(tokens.get("refreshToken").asText()).andExpect(status().isUnauthorized());
        }

        @Test
        void logoutRevocaLaSesionYEsIdempotente() throws Exception {
            JsonNode tokens = body(login(registered(), PASSWORD));
            String refreshToken = tokens.get("refreshToken").asText();

            logout(refreshToken).andExpect(status().isNoContent());
            logout(refreshToken).andExpect(status().isNoContent());

            refresh(refreshToken).andExpect(status().isUnauthorized());
        }

        @Test
        void accessTokenVencidoOAlteradoDa401() throws Exception {
            JsonNode tokens = body(login(registered(), PASSWORD));
            String access = tokens.get("accessToken").asText();

            mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + access + "x"))
                    .andExpect(status().isUnauthorized())
                    .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));

            clock.advance(Duration.ofMinutes(16));
            mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + access))
                    .andExpect(status().isUnauthorized());
        }
    }

    // =============================================================== recuperación

    @Nested
    class Recuperacion {

        @Test
        void correoInexistenteResponde202SinEnviarNada() throws Exception {
            String email = uniqueEmail();
            forgot(email).andExpect(status().isAccepted());

            ArgumentCaptor<SimpleMailMessage> captor = ArgumentCaptor.forClass(SimpleMailMessage.class);
            verify(mailSender, after(500).atLeast(0)).send(captor.capture());
            assertThat(captor.getAllValues())
                    .noneMatch(m -> m.getTo() != null && List.of(m.getTo()).contains(email));
        }

        @Test
        void flujoCompletoCambiaLaContrasenaYCierraLasSesiones() throws Exception {
            String email = registered();
            JsonNode oldSession = body(login(email, PASSWORD));

            forgot(email).andExpect(status().isAccepted());
            String code = capturedCode(email, 1);

            reset(code.toLowerCase(), "NuevaClave2026").andExpect(status().isNoContent());

            login(email, PASSWORD).andExpect(status().isUnauthorized());
            login(email, "NuevaClave2026").andExpect(status().isOk());
            refresh(oldSession.get("refreshToken").asText()).andExpect(status().isUnauthorized());

            // El código es de un solo uso
            reset(code, "OtraClave2026").andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("INVALID_RESET_CODE"));
        }

        @Test
        void codigoVencidoEsRechazado() throws Exception {
            String email = registered();
            forgot(email).andExpect(status().isAccepted());
            String code = capturedCode(email, 1);

            clock.advance(Duration.ofMinutes(31));

            reset(code, "NuevaClave2026").andExpect(status().isBadRequest());
        }

        @Test
        void soloElUltimoCodigoSolicitadoEsValido() throws Exception {
            String email = registered();
            forgot(email).andExpect(status().isAccepted());
            String first = capturedCode(email, 1);
            forgot(email).andExpect(status().isAccepted());
            String second = capturedCode(email, 2);

            reset(first, "NuevaClave2026").andExpect(status().isBadRequest());
            reset(second, "NuevaClave2026").andExpect(status().isNoContent());
        }
    }

    // =============================================================== sesiones y autorización

    @Nested
    class SesionesYRoles {

        @Test
        void listaYCierraSesionesPropias() throws Exception {
            String email = registered();
            JsonNode phone = body(loginFrom(email, "Android · Pixel 8"));
            JsonNode tablet = body(loginFrom(email, "iPad"));

            JsonNode sessions = body(mvc.perform(get("/api/v1/auth/sessions").header("Authorization", bearer(phone)))
                    .andExpect(status().isOk()));
            // registro + 2 logins = 3 sesiones
            assertThat(sessions).hasSize(3);

            String tabletSession = null;
            for (JsonNode s : sessions) {
                if ("iPad".equals(s.path("device").asText())) {
                    tabletSession = s.get("id").asText();
                }
            }
            assertThat(tabletSession).isNotNull();

            mvc.perform(delete("/api/v1/auth/sessions/" + tabletSession).header("Authorization", bearer(phone)))
                    .andExpect(status().isNoContent());
            refresh(tablet.get("refreshToken").asText()).andExpect(status().isUnauthorized());
            refresh(phone.get("refreshToken").asText()).andExpect(status().isOk());
        }

        @Test
        void noPuedeCerrarSesionesDeOtroUsuario() throws Exception {
            JsonNode victim = body(login(registered(), PASSWORD));
            JsonNode attacker = body(login(registered(), PASSWORD));
            JsonNode victimSessions = body(mvc.perform(get("/api/v1/auth/sessions")
                    .header("Authorization", bearer(victim))));

            mvc.perform(delete("/api/v1/auth/sessions/" + victimSessions.get(0).get("id").asText())
                            .header("Authorization", bearer(attacker)))
                    .andExpect(status().isNotFound());
            mvc.perform(delete("/api/v1/auth/sessions/" + UUID.randomUUID())
                            .header("Authorization", bearer(attacker)))
                    .andExpect(status().isNotFound());
        }

        @Test
        void pacienteNoAccedeARutasDeAdministrador() throws Exception {
            JsonNode patient = body(login(registered(), PASSWORD));

            mvc.perform(get("/api/v1/admin/dashboard").header("Authorization", bearer(patient)))
                    .andExpect(status().isForbidden())
                    .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
            mvc.perform(get("/api/v1/admin/dashboard"))
                    .andExpect(status().isUnauthorized());
        }
    }

    // =============================================================== helpers

    private static int sequence = 0;

    private static synchronized String uniqueEmail() {
        return "u" + (++sequence) + "-" + UUID.randomUUID().toString().substring(0, 8) + "@test.dev";
    }

    private static String uniqueDocument() {
        return String.valueOf(Math.abs(UUID.randomUUID().getMostSignificantBits()) % 10_000_000_000L + 10_000L);
    }

    private Map<String, Object> registerBody(String email, String document) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("email", email);
        body.put("password", PASSWORD);
        body.put("firstName", "Prueba");
        body.put("lastName", "Ficticia");
        body.put("documentType", "CC");
        body.put("documentNumber", document);
        body.put("phone", "3001234567");
        body.put("birthDate", "1990-05-20");
        body.put("acceptPrivacyPolicy", true);
        return body;
    }

    private ResultActions register(String email, String document) throws Exception {
        return mvc.perform(post("/api/v1/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(registerBody(email, document))));
    }

    private String registered() throws Exception {
        String email = uniqueEmail();
        register(email, uniqueDocument()).andExpect(status().isCreated());
        return email;
    }

    private ResultActions login(String email, String password) throws Exception {
        return mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("email", email, "password", password))));
    }

    private ResultActions loginFrom(String email, String device) throws Exception {
        return mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("email", email, "password", PASSWORD, "deviceName", device))));
    }

    private ResultActions refresh(String refreshToken) throws Exception {
        return mvc.perform(post("/api/v1/auth/refresh").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("refreshToken", refreshToken))));
    }

    private ResultActions logout(String refreshToken) throws Exception {
        return mvc.perform(post("/api/v1/auth/logout").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("refreshToken", refreshToken))));
    }

    private ResultActions forgot(String email) throws Exception {
        return mvc.perform(post("/api/v1/auth/forgot-password").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("email", email))));
    }

    private ResultActions reset(String code, String newPassword) throws Exception {
        return mvc.perform(post("/api/v1/auth/reset-password").contentType(MediaType.APPLICATION_JSON)
                .content(json.writeValueAsString(Map.of("code", code, "newPassword", newPassword))));
    }

    /**
     * Espera el correo número {@code nth} enviado a {@code email} y extrae el código.
     * El envío es asíncrono, así que se filtra por destinatario (único por prueba).
     */
    private String capturedCode(String email, int nth) {
        long deadline = System.currentTimeMillis() + 5_000;
        while (true) {
            ArgumentCaptor<SimpleMailMessage> captor = ArgumentCaptor.forClass(SimpleMailMessage.class);
            verify(mailSender, org.mockito.Mockito.atLeast(0)).send(captor.capture());
            List<SimpleMailMessage> mine = captor.getAllValues().stream()
                    .filter(m -> m.getTo() != null && List.of(m.getTo()).contains(email))
                    .toList();
            if (mine.size() >= nth) {
                Matcher matcher = Pattern.compile("Tu código es: ([0-9A-Z]{5}-[0-9A-Z]{5})")
                        .matcher(mine.get(nth - 1).getText());
                assertThat(matcher.find()).as("el correo contiene el código").isTrue();
                return matcher.group(1);
            }
            assertThat(System.currentTimeMillis()).as("esperando el correo a " + email).isLessThan(deadline);
            try {
                Thread.sleep(50);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                throw new IllegalStateException(e);
            }
        }
    }

    private JsonNode body(ResultActions result) throws Exception {
        return json.readTree(result.andReturn().getResponse().getContentAsString());
    }

    private static String bearer(JsonNode tokens) {
        return "Bearer " + tokens.get("accessToken").asText();
    }

    @TestConfiguration
    static class ClockConfig {

        @Bean
        @Primary
        MutableClock testClock() {
            return new MutableClock(Instant.now());
        }
    }
}
