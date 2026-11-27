package com.mediturno.appointments;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mediturno.support.IntegrationTest;
import com.mediturno.support.MutableClock;
import com.mediturno.support.TestUsers;
import com.mediturno.support.TestUsers.TestAccount;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

/**
 * Ciclo de vida completo de las citas contra PostgreSQL real, incluida la prueba de concurrencia:
 * varios pacientes reservando el mismo turno al mismo tiempo → exactamente una reserva.
 */
@IntegrationTest
@Import({TestUsers.class, AppointmentsIT.ClockConfig.class})
class AppointmentsIT {

    private static final ZoneId BOGOTA = ZoneId.of("America/Bogota");

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper json;

    @Autowired
    private TestUsers users;

    @Autowired
    private MutableClock clock;

    @Autowired
    private JdbcTemplate jdbc;

    private TestAccount doctor;
    private long cardiology;
    private LocalDate tomorrow;

    @BeforeEach
    void setUp() throws Exception {
        clock.reset();
        cardiology = jdbc.queryForObject("SELECT id FROM specialties WHERE name = 'Cardiología'", Long.class);
        doctor = doctorWithFullWeek("Cardiología");
        tomorrow = LocalDate.now(clock.withZone(BOGOTA)).plusDays(1);
    }

    // =============================================================== disponibilidad y reserva

    @Test
    void ofreceTurnosYReservaUnoQueDejaDeOfrecerse() throws Exception {
        TestAccount patient = users.patient();
        String ten = at(tomorrow, 10, 0);
        assertThat(slotsOf(doctor, tomorrow)).contains(ten);

        book(patient, doctor, cardiology, ten, "Control de presión")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.startAt").value(org.hamcrest.Matchers.endsWith("-05:00")))
                .andExpect(jsonPath("$.specialty.name").value("Cardiología"))
                .andExpect(jsonPath("$.actions.canCancel").value(true))
                .andExpect(jsonPath("$.actions.canConfirm").value(false));

        assertThat(slotsOf(doctor, tomorrow)).doesNotContain(ten);
    }

    @Test
    void unTurnoYaTomadoDa409() throws Exception {
        String ten = at(tomorrow, 10, 0);
        book(users.patient(), doctor, cardiology, ten, null).andExpect(status().isCreated());

        book(users.patient(), doctor, cardiology, ten, null)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SLOT_UNAVAILABLE"));
    }

    @Test
    void soloSeAceptanTurnosExactos() throws Exception {
        book(users.patient(), doctor, cardiology, at(tomorrow, 10, 10), null)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SLOT_UNAVAILABLE"));
    }

    @Test
    void laEspecialidadDebeSerDelMedico() throws Exception {
        long pediatrics = jdbc.queryForObject("SELECT id FROM specialties WHERE name = 'Pediatría'", Long.class);

        book(users.patient(), doctor, pediatrics, at(tomorrow, 10, 0), null)
                .andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.detail").value("El médico no atiende la especialidad seleccionada."));
    }

    @Test
    void unPacienteNoPuedeTenerDosCitasALaMismaHora() throws Exception {
        TestAccount patient = users.patient();
        TestAccount other = doctorWithFullWeek("Cardiología");
        book(patient, doctor, cardiology, at(tomorrow, 11, 0), null).andExpect(status().isCreated());

        book(patient, other, cardiology, at(tomorrow, 11, 0), null)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.detail").value("Ya tienes otra cita activa en ese horario."));
    }

    @Test
    void soloUnPacienteObtieneElTurnoCuandoReservanALaVez() throws Exception {
        int contenders = 10;
        List<TestAccount> patients = new ArrayList<>();
        for (int i = 0; i < contenders; i++) {
            patients.add(users.patient());
        }
        String slot = at(tomorrow, 15, 0);
        CountDownLatch start = new CountDownLatch(1);
        ExecutorService pool = Executors.newFixedThreadPool(contenders);
        List<Future<Integer>> results = new ArrayList<>();
        for (TestAccount patient : patients) {
            Callable<Integer> attempt = () -> {
                start.await();
                return book(patient, doctor, cardiology, slot, null).andReturn().getResponse().getStatus();
            };
            results.add(pool.submit(attempt));
        }
        start.countDown(); // todos salen al mismo tiempo
        List<Integer> statuses = new ArrayList<>();
        for (Future<Integer> result : results) {
            statuses.add(result.get());
        }
        pool.shutdown();

        assertThat(statuses).filteredOn(s -> s == 201).hasSize(1);
        assertThat(statuses).filteredOn(s -> s == 409).hasSize(contenders - 1);
        assertThat(jdbc.queryForObject("""
                SELECT count(*) FROM appointments
                WHERE doctor_id = ? AND start_at = ?::timestamptz AND status IN ('PENDING','CONFIRMED')""",
                Integer.class, doctor.profileId(), slot)).isEqualTo(1);
    }

    // =============================================================== acceso y estados

    @Test
    void soloLosParticipantesVenLaCita() throws Exception {
        TestAccount patient = users.patient();
        long id = bookOk(patient, at(tomorrow, 9, 0));

        mvc.perform(get("/api/v1/appointments/" + id).header("Authorization", users.patient().bearer()))
                .andExpect(status().isNotFound());
        mvc.perform(get("/api/v1/appointments/" + id).header("Authorization", doctorWithFullWeek("Cardiología").bearer()))
                .andExpect(status().isNotFound());
        mvc.perform(get("/api/v1/appointments/" + id).header("Authorization", doctor.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.patient.documentNumber").exists())
                .andExpect(jsonPath("$.actions.canConfirm").value(true));
        mvc.perform(get("/api/v1/appointments/" + id).header("Authorization", users.admin().bearer()))
                .andExpect(status().isOk());
    }

    @Test
    void elMedicoConfirmaYElPacienteNo() throws Exception {
        TestAccount patient = users.patient();
        long id = bookOk(patient, at(tomorrow, 9, 30));

        mvc.perform(patch("/api/v1/appointments/" + id + "/confirm").header("Authorization", patient.bearer()))
                .andExpect(status().isForbidden());
        mvc.perform(patch("/api/v1/appointments/" + id + "/confirm").header("Authorization", doctor.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("CONFIRMED"));
        // Confirmar dos veces no es una transición válida
        mvc.perform(patch("/api/v1/appointments/" + id + "/confirm").header("Authorization", doctor.bearer()))
                .andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.code").value("INVALID_STATE_TRANSITION"));
    }

    @Test
    void cancelarLiberaElTurnoYRespetaElPlazoDelPaciente() throws Exception {
        TestAccount patient = users.patient();
        String slot = at(tomorrow, 12, 0);
        long id = bookOk(patient, slot);

        cancel(patient, id).andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("CANCELLED"))
                .andExpect(jsonPath("$.cancelledBy").value("PATIENT"));
        assertThat(slotsOf(doctor, tomorrow)).contains(slot);

        // Nueva cita y el reloj a 1 hora del inicio: el paciente ya no puede cancelar
        long late = bookOk(patient, slot);
        clock.advance(Duration.between(clock.instant(), OffsetDateTime.parse(slot).toInstant()).minusHours(1));
        patient = users.reauth(patient);
        cancel(patient, late).andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.detail").value("Solo puedes cancelar hasta 2 horas antes de la cita."));
        // El médico sí puede
        cancel(users.reauth(doctor), late).andExpect(status().isOk())
                .andExpect(jsonPath("$.cancelledBy").value("DOCTOR"));
    }

    @Test
    void reprogramarEsAtomico() throws Exception {
        TestAccount patient = users.patient();
        long id = bookOk(patient, at(tomorrow, 13, 0));

        JsonNode moved = body(reschedule(patient, id, at(tomorrow, 14, 0)).andExpect(status().isOk()));
        assertThat(moved.get("rescheduledFromId").asLong()).isEqualTo(id);
        assertThat(moved.get("status").asText()).isEqualTo("PENDING");
        assertThat(statusOf(id)).isEqualTo("CANCELLED");
        assertThat(slotsOf(doctor, tomorrow)).contains(at(tomorrow, 13, 0));

        // Reprogramar a un turno ocupado: 409 y la cita original queda intacta (rollback completo)
        long newId = moved.get("id").asLong();
        bookOk(users.patient(), at(tomorrow, 16, 0));
        reschedule(patient, newId, at(tomorrow, 16, 0)).andExpect(status().isConflict());
        assertThat(statusOf(newId)).isEqualTo("PENDING");
    }

    @Test
    void atencionConHistoriaClinicaYPrivacidad() throws Exception {
        TestAccount patient = users.patient();
        String slot = at(tomorrow, 8, 0);
        long id = bookOk(patient, slot);

        mvc.perform(patch("/api/v1/appointments/" + id + "/complete").header("Authorization", doctor.bearer()))
                .andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.detail").value("La cita aún no ha empezado."));

        clock.advance(Duration.between(clock.instant(), OffsetDateTime.parse(slot).toInstant()).plusMinutes(5));
        TestAccount doc = users.reauth(doctor);
        mvc.perform(patch("/api/v1/appointments/" + id + "/complete").header("Authorization", doc.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"notes\":\"Sin diagnóstico\"}"))
                .andExpect(status().isUnprocessableEntity());
        mvc.perform(patch("/api/v1/appointments/" + id + "/complete").header("Authorization", doc.bearer())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsString(Map.of(
                                "chiefComplaint", "Dolor torácico ficticio",
                                "diagnosis", "Diagnóstico ficticio de prueba",
                                "prescription", "Indicaciones ficticias"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("COMPLETED"))
                .andExpect(jsonPath("$.hasMedicalRecord").value(true));

        TestAccount pat = users.reauth(patient);
        mvc.perform(get("/api/v1/appointments/" + id + "/medical-record").header("Authorization", pat.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.diagnosis").value("Diagnóstico ficticio de prueba"));
        mvc.perform(get("/api/v1/appointments/" + id + "/medical-record").header("Authorization", users.admin().bearer()))
                .andExpect(status().isForbidden());

        // Lecturas auditadas, sin contenido clínico en la auditoría
        assertThat(jdbc.queryForObject("SELECT count(*) FROM audit_logs WHERE action = 'MEDICAL_RECORD_VIEWED'",
                Integer.class)).isGreaterThanOrEqualTo(1);
        assertThat(jdbc.queryForObject("SELECT count(*) FROM audit_logs WHERE details::text LIKE '%ficticio%'",
                Integer.class)).isZero();

        // Pasa al historial del paciente
        mvc.perform(get("/api/v1/appointments/my").param("scope", "history").header("Authorization", pat.bearer()))
                .andExpect(jsonPath("$.content[0].id").value(id))
                .andExpect(jsonPath("$.content[0].hasMedicalRecord").value(true));
    }

    @Test
    void inasistencia() throws Exception {
        String slot = at(tomorrow, 17, 0);
        long id = bookOk(users.patient(), slot);
        clock.advance(Duration.between(clock.instant(), OffsetDateTime.parse(slot).toInstant()).plusMinutes(20));

        mvc.perform(patch("/api/v1/appointments/" + id + "/no-show").header("Authorization", users.reauth(doctor).bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("NO_SHOW"));
    }

    @Test
    void agendaYPacientesDelMedico() throws Exception {
        TestAccount patient = users.patient();
        bookOk(patient, at(tomorrow, 10, 30));
        bookOk(users.patient(), at(tomorrow, 11, 30));

        mvc.perform(get("/api/v1/doctors/me/appointments").param("from", tomorrow.toString())
                        .param("to", tomorrow.toString()).header("Authorization", doctor.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].startAt").value(org.hamcrest.Matchers.startsWith(tomorrow + "T10:30")));
        mvc.perform(get("/api/v1/doctors/me/patients").header("Authorization", doctor.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
        mvc.perform(get("/api/v1/doctors/me/appointments").header("Authorization", patient.bearer()))
                .andExpect(status().isForbidden());
    }

    @Test
    void misProximasCitas() throws Exception {
        TestAccount patient = users.patient();
        bookOk(patient, at(tomorrow, 9, 0));
        bookOk(patient, at(tomorrow.plusDays(1), 9, 0));

        mvc.perform(get("/api/v1/appointments/my").header("Authorization", patient.bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.content[0].startAt").value(org.hamcrest.Matchers.startsWith(tomorrow.toString())));
    }

    // =============================================================== helpers

    private TestAccount doctorWithFullWeek(String specialty) throws Exception {
        TestAccount account = users.doctor("Agenda", "Prueba", specialty);
        for (int day = 1; day <= 7; day++) {
            mvc.perform(post("/api/v1/doctors/me/schedules").header("Authorization", account.bearer())
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(json.writeValueAsString(Map.of("dayOfWeek", day, "startTime", "08:00",
                                    "endTime", "18:00", "slotMinutes", 30))))
                    .andExpect(status().isCreated());
        }
        return account;
    }

    private static String at(LocalDate date, int hour, int minute) {
        return date.atTime(hour, minute).atZone(BOGOTA).toOffsetDateTime().toString();
    }

    private List<String> slotsOf(TestAccount doctorAccount, LocalDate date) throws Exception {
        JsonNode days = body(mvc.perform(get("/api/v1/doctors/" + doctorAccount.profileId() + "/availability")
                .param("from", date.toString()).param("to", date.toString())
                .header("Authorization", doctorAccount.bearer())));
        List<String> result = new ArrayList<>();
        for (JsonNode day : days) {
            for (JsonNode slot : day.get("slots")) {
                // Normaliza al formato de at(): mismo instante, misma representación
                result.add(OffsetDateTime.parse(slot.get("startAt").asText()).toString());
            }
        }
        return result;
    }

    private ResultActions book(TestAccount patient, TestAccount doctorAccount, long specialtyId, String startAt,
                               String reason) throws Exception {
        Map<String, Object> request = new HashMap<>();
        request.put("doctorId", doctorAccount.profileId());
        request.put("specialtyId", specialtyId);
        request.put("startAt", startAt);
        request.put("reason", reason);
        return mvc.perform(post("/api/v1/appointments").header("Authorization", patient.bearer())
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(request)));
    }

    private long bookOk(TestAccount patient, String startAt) throws Exception {
        return body(book(patient, doctor, cardiology, startAt, null).andExpect(status().isCreated()))
                .get("id").asLong();
    }

    private ResultActions cancel(TestAccount account, long id) throws Exception {
        return mvc.perform(patch("/api/v1/appointments/" + id + "/cancel").header("Authorization", account.bearer())
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"Prueba\"}"));
    }

    private ResultActions reschedule(TestAccount account, long id, String startAt) throws Exception {
        return mvc.perform(patch("/api/v1/appointments/" + id + "/reschedule").header("Authorization", account.bearer())
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("startAt", startAt))));
    }

    private String statusOf(long id) {
        return jdbc.queryForObject("SELECT status FROM appointments WHERE id = ?", String.class, id);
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
