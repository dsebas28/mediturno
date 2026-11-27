package com.mediturno.notifications;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mediturno.notifications.push.PushGateway;
import com.mediturno.notifications.push.PushGateway.PushException;
import com.mediturno.notifications.push.PushGateway.PushResult;
import com.mediturno.notifications.service.NotificationDispatchService;
import com.mediturno.support.IntegrationTest;
import com.mediturno.support.MutableClock;
import com.mediturno.support.TestUsers;
import com.mediturno.support.TestUsers.TestAccount;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

/**
 * Notificaciones de punta a punta: eventos de citas → filas programadas → despacho (push simulado)
 * → centro de notificaciones, con preferencias, recordatorios y avisos administrativos.
 */
@IntegrationTest
@Import({TestUsers.class, NotificationsIT.ClockConfig.class})
class NotificationsIT {

    private static final ZoneId BOGOTA = ZoneId.of("America/Bogota");

    @Autowired private MockMvc mvc;
    @Autowired private ObjectMapper json;
    @Autowired private TestUsers users;
    @Autowired private MutableClock clock;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private NotificationDispatchService dispatcher;

    @MockitoBean private PushGateway push;

    private TestAccount doctor;
    private TestAccount patient;
    private long cardiology;
    /** Pasado mañana a las 10:00: ambos recordatorios (24 h y 1 h) quedan en el futuro. */
    private String slot;

    @BeforeEach
    void setUp() throws Exception {
        clock.reset();
        when(push.isEnabled()).thenReturn(true);
        when(push.send(any(), anyString(), anyString(), anyMap())).thenReturn(new PushResult(1, Set.of()));
        cardiology = jdbc.queryForObject("SELECT id FROM specialties WHERE name = 'Cardiología'", Long.class);
        doctor = users.doctor("Aviso", "Prueba", "Cardiología");
        mvc.perform(post("/api/v1/doctors/me/schedules").header("Authorization", doctor.bearer())
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"dayOfWeek\":%d,\"startTime\":\"08:00\",\"endTime\":\"18:00\",\"slotMinutes\":30}"
                        .formatted(target().getDayOfWeek().getValue())))
                .andExpect(status().isCreated());
        patient = users.patient();
        slot = target().atTime(10, 0).atZone(BOGOTA).toOffsetDateTime().toString();
    }

    @Test
    void reservarNotificaAAmbosYProgramaRecordatoriosOcultos() throws Exception {
        long id = book();

        assertThat(titles(patient)).containsExactly("Cita reservada");
        assertThat(titles(doctor)).containsExactly("Nueva cita por confirmar");
        assertThat(jdbc.queryForObject("""
                SELECT count(*) FROM notifications
                WHERE appointment_id = ? AND type = 'APPOINTMENT_REMINDER' AND status = 'SCHEDULED'""",
                Integer.class, id)).isEqualTo(2);
        mvc.perform(get("/api/v1/notifications/unread-count").header("Authorization", patient.bearer()))
                .andExpect(jsonPath("$.unread").value(1));
    }

    @Test
    void elDespachoEnviaPushYEliminaTokensInvalidos() throws Exception {
        registerDevice(patient, "token-valido");
        registerDevice(patient, "token-viejo");
        when(push.send(any(), anyString(), anyString(), anyMap()))
                .thenReturn(new PushResult(1, Set.of("token-viejo")));
        book();

        dispatcher.dispatchDue();

        verify(push).send(org.mockito.ArgumentMatchers.argThat(tokens -> tokens.containsAll(
                List.of("token-valido", "token-viejo"))), anyString(), anyString(), anyMap());
        assertThat(jdbc.queryForList("SELECT fcm_token FROM device_tokens WHERE user_id = ?", String.class,
                patient.userId())).containsExactly("token-valido");
        assertThat(jdbc.queryForObject("""
                SELECT count(*) FROM notifications WHERE user_id = ? AND status = 'SENT'""",
                Integer.class, patient.userId())).isEqualTo(1);
    }

    @Test
    void unFalloDePushSeReintentaMasTarde() throws Exception {
        registerDevice(patient, "token-x");
        when(push.send(any(), anyString(), anyString(), anyMap()))
                .thenThrow(new PushException("FCM no disponible", null));
        book();

        dispatcher.dispatchDue();

        Map<String, Object> row = jdbc.queryForMap("""
                SELECT status, attempts, scheduled_at > now() AS postponed FROM notifications
                WHERE user_id = ? AND type = 'APPOINTMENT_CREATED'""", patient.userId());
        assertThat(row.get("status")).isEqualTo("SCHEDULED");
        assertThat(((Number) row.get("attempts")).intValue()).isEqualTo(1);
        assertThat(row.get("postponed")).isEqualTo(true);
    }

    @Test
    void elRecordatorioSeEntregaCuandoVence() throws Exception {
        long id = book();
        dispatcher.dispatchDue();

        // 23 h antes de la cita: el recordatorio de 24 h ya venció
        advanceTo(OffsetDateTime.parse(slot).toInstant().minus(Duration.ofHours(23)));
        dispatcher.dispatchDue();

        assertThat(titles(users.reauth(patient))).contains("Tu cita es mañana");
        assertThat(statusOfReminders(id)).containsExactlyInAnyOrder("SENT", "SCHEDULED");
    }

    @Test
    void cancelarDescartaRecordatoriosYAvisaALaOtraParte() throws Exception {
        long id = book();

        mvc.perform(patch("/api/v1/appointments/" + id + "/cancel").header("Authorization", patient.bearer())
                        .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Viaje\"}"))
                .andExpect(status().isOk());

        assertThat(statusOfReminders(id)).containsOnly("SKIPPED");
        assertThat(titles(doctor)).contains("Cita cancelada");
        // Quien cancela no recibe aviso de su propia acción
        assertThat(titles(patient)).doesNotContain("Tu cita fue cancelada");
    }

    @Test
    void confirmarAvisaAlPaciente() throws Exception {
        long id = book();

        mvc.perform(patch("/api/v1/appointments/" + id + "/confirm").header("Authorization", doctor.bearer()))
                .andExpect(status().isOk());

        assertThat(titles(patient)).contains("Cita confirmada");
    }

    @Test
    void lasPreferenciasDesactivanRecordatoriosYPush() throws Exception {
        registerDevice(patient, "token-pref");
        mvc.perform(put("/api/v1/notifications/preferences").header("Authorization", patient.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"appointmentReminders\":false,\"appointmentUpdates\":true,"
                                + "\"adminMessages\":true,\"pushEnabled\":false}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.pushEnabled").value(false))
                .andExpect(jsonPath("$.pushAvailable").value(true));
        long id = book();

        dispatcher.dispatchDue();
        advanceTo(OffsetDateTime.parse(slot).toInstant().minus(Duration.ofMinutes(30)));
        dispatcher.dispatchDue();

        // Ningún push a ESTE paciente (el despachador también procesa pendientes de otras pruebas)
        verify(push, never()).send(org.mockito.ArgumentMatchers.argThat(tokens -> tokens.contains("token-pref")),
                anyString(), anyString(), anyMap());
        assertThat(statusOfReminders(id)).containsOnly("SKIPPED");
        assertThat(titles(users.reauth(patient))).containsExactly("Cita reservada"); // sigue en la app
    }

    @Test
    void marcarLeidasYNoTocarLasDeOtros() throws Exception {
        book();
        JsonNode mine = body(mvc.perform(get("/api/v1/notifications").header("Authorization", patient.bearer())));
        long notificationId = mine.get("content").get(0).get("id").asLong();

        mvc.perform(patch("/api/v1/notifications/" + notificationId + "/read").header("Authorization", doctor.bearer()))
                .andExpect(status().isNotFound());
        mvc.perform(patch("/api/v1/notifications/" + notificationId + "/read").header("Authorization", patient.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.read").value(true));
        mvc.perform(patch("/api/v1/notifications/read-all").header("Authorization", doctor.bearer()))
                .andExpect(jsonPath("$.updated").value(1));
        mvc.perform(get("/api/v1/notifications/unread-count").header("Authorization", doctor.bearer()))
                .andExpect(jsonPath("$.unread").value(0));
    }

    @Test
    void unDispositivoPasaAlUltimoUsuarioQueLoRegistra() throws Exception {
        registerDevice(patient, "token-compartido");
        registerDevice(doctor, "token-compartido");

        assertThat(jdbc.queryForObject("SELECT user_id FROM device_tokens WHERE fcm_token = 'token-compartido'",
                Long.class)).isEqualTo(doctor.userId());
    }

    @Test
    void avisoAdministrativoSoloAlPublicoElegido() throws Exception {
        TestAccount admin = users.admin();

        mvc.perform(post("/api/v1/admin/notifications").header("Authorization", patient.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"x\",\"body\":\"y\",\"audience\":\"ALL\"}"))
                .andExpect(status().isForbidden());

        JsonNode result = body(mvc.perform(post("/api/v1/admin/notifications").header("Authorization", admin.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"Mantenimiento\",\"body\":\"El sistema estará en mantenimiento.\","
                                + "\"audience\":\"PATIENTS\"}"))
                .andExpect(status().isCreated()));

        assertThat(result.get("recipients").asInt()).isGreaterThanOrEqualTo(1);
        assertThat(titles(patient)).contains("Mantenimiento");
        assertThat(titles(doctor)).doesNotContain("Mantenimiento");
    }

    // =============================================================== helpers

    private LocalDate target() {
        return LocalDate.now(clock.withZone(BOGOTA)).plusDays(2);
    }

    private long book() throws Exception {
        return body(mvc.perform(post("/api/v1/appointments").header("Authorization", patient.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsString(Map.of("doctorId", doctor.profileId(),
                                "specialtyId", cardiology, "startAt", slot))))
                .andExpect(status().isCreated())).get("id").asLong();
    }

    private void registerDevice(TestAccount account, String token) throws Exception {
        mvc.perform(post("/api/v1/notifications/devices").header("Authorization", account.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"%s\",\"platform\":\"ANDROID\"}".formatted(token)))
                .andExpect(status().isNoContent());
    }

    private List<String> titles(TestAccount account) throws Exception {
        JsonNode page = body(mvc.perform(get("/api/v1/notifications").header("Authorization", account.bearer()))
                .andExpect(status().isOk()));
        return page.get("content").findValuesAsText("title");
    }

    private List<String> statusOfReminders(long appointmentId) {
        return jdbc.queryForList("""
                SELECT status FROM notifications WHERE appointment_id = ? AND type = 'APPOINTMENT_REMINDER'""",
                String.class, appointmentId);
    }

    private void advanceTo(Instant instant) {
        clock.advance(Duration.between(clock.instant(), instant));
    }

    private JsonNode body(ResultActions result) throws Exception {
        return json.readTree(result.andReturn().getResponse().getContentAsString());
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
