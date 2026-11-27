package com.mediturno.doctors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mediturno.support.IntegrationTest;
import com.mediturno.support.TestUsers;
import com.mediturno.support.TestUsers.TestAccount;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.Map;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

/**
 * Especialidades, buscador y perfiles de médicos, perfil del paciente y agenda del médico,
 * con énfasis en autorización por rol y en que cada usuario solo toque lo suyo.
 */
@IntegrationTest
@Import(TestUsers.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class DoctorsAndPatientsIT {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private ObjectMapper json;

    @Autowired
    private TestUsers users;

    @Autowired
    private JdbcTemplate jdbc;

    private TestAccount cardiologist;
    private TestAccount pediatrician;
    private TestAccount patient;

    @BeforeAll
    void createUsers() throws Exception {
        cardiologist = users.doctor("Ximena", "Zuluaga", "Cardiología", "Medicina General");
        pediatrician = users.doctor("Wilson", "Quintero", "Pediatría");
        patient = users.patient();
    }

    // =============================================================== especialidades y buscador

    @Nested
    class Catalogo {

        @Test
        void especialidadesActivasConConteoDeMedicos() throws Exception {
            JsonNode list = body(mvc.perform(get("/api/v1/specialties").header("Authorization", patient.bearer()))
                    .andExpect(status().isOk()));

            assertThat(list).hasSize(10);
            JsonNode cardio = find(list, "name", "Cardiología");
            assertThat(cardio.get("doctorCount").asLong()).isGreaterThanOrEqualTo(1);
            assertThat(cardio.get("icon").asText()).isEqualTo("heart");
        }

        @Test
        void requiereAutenticacion() throws Exception {
            mvc.perform(get("/api/v1/specialties")).andExpect(status().isUnauthorized());
        }

        @Test
        void filtraPorEspecialidad() throws Exception {
            long pediatrics = specialtyId("Pediatría");

            mvc.perform(get("/api/v1/doctors").param("specialtyId", String.valueOf(pediatrics))
                            .header("Authorization", patient.bearer()))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.content[*].lastName", hasItem("Quintero")))
                    .andExpect(jsonPath("$.content[*].lastName", not(hasItem("Zuluaga"))))
                    .andExpect(jsonPath("$.content[*].specialties[*].name", everyItem(org.hamcrest.Matchers.notNullValue())));
        }

        @Test
        void buscaPorNombreSinDistinguirMayusculas() throws Exception {
            mvc.perform(get("/api/v1/doctors").param("q", "ximena zulu").header("Authorization", patient.bearer()))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.totalElements").value(1))
                    .andExpect(jsonPath("$.content[0].firstName").value("Ximena"))
                    .andExpect(jsonPath("$.content[0].specialties.length()").value(2));
        }

        @Test
        void losComodinesDeLikeSeEscapan() throws Exception {
            mvc.perform(get("/api/v1/doctors").param("q", "%").header("Authorization", patient.bearer()))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.totalElements").value(0));
        }

        @Test
        void medicoInactivoNoApareceNiTienePerfilPublico() throws Exception {
            TestAccount retired = users.doctor("Retirado", "Inactivo", "Dermatología");
            jdbc.update("UPDATE doctors SET active = false WHERE id = ?", retired.profileId());

            mvc.perform(get("/api/v1/doctors").param("q", "Retirado").header("Authorization", patient.bearer()))
                    .andExpect(jsonPath("$.totalElements").value(0));
            mvc.perform(get("/api/v1/doctors/" + retired.profileId()).header("Authorization", patient.bearer()))
                    .andExpect(status().isNotFound());
        }

        @Test
        void perfilPublicoNoExponeDatosDeContacto() throws Exception {
            mvc.perform(get("/api/v1/doctors/" + cardiologist.profileId()).header("Authorization", patient.bearer()))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.licenseNumber").exists())
                    .andExpect(jsonPath("$.phone").doesNotExist())
                    .andExpect(jsonPath("$.email").doesNotExist());
        }

        @Test
        void ordenamientoInvalidoDa400() throws Exception {
            mvc.perform(get("/api/v1/doctors").param("sort", "passwordHash").header("Authorization", patient.bearer()))
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
        }
    }

    // =============================================================== perfiles

    @Nested
    class Perfiles {

        @Test
        void pacienteConsultaYActualizaSuPerfilSinCambiarDocumento() throws Exception {
            String document = body(mvc.perform(get("/api/v1/patients/me").header("Authorization", patient.bearer())))
                    .get("documentNumber").asText();

            Map<String, Object> update = new HashMap<>();
            update.put("firstName", "Paciente");
            update.put("lastName", "Actualizado");
            update.put("phone", "3105551234");
            update.put("gender", "UNDISCLOSED");
            update.put("eps", "EPS Ficticia");
            update.put("documentNumber", "999"); // campo desconocido: se ignora

            mvc.perform(put("/api/v1/patients/me").header("Authorization", patient.bearer())
                            .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(update)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.lastName").value("Actualizado"))
                    .andExpect(jsonPath("$.email").value(patient.email()))
                    .andExpect(jsonPath("$.documentNumber").value(document));
        }

        @Test
        void unMedicoNoAccedeAlPerfilDePaciente() throws Exception {
            mvc.perform(get("/api/v1/patients/me").header("Authorization", cardiologist.bearer()))
                    .andExpect(status().isForbidden());
        }

        @Test
        void medicoActualizaSuPerfilProfesional() throws Exception {
            mvc.perform(put("/api/v1/doctors/me").header("Authorization", pediatrician.bearer())
                            .contentType(MediaType.APPLICATION_JSON)
                            .content("{\"bio\":\"Pediatra ficticio\",\"phone\":\"3001112233\",\"consultationMinutes\":20}"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.consultationMinutes").value(20))
                    .andExpect(jsonPath("$.specialties[0].name").value("Pediatría"));

            assertThat(jdbc.queryForObject("""
                    SELECT count(*) FROM audit_logs WHERE action = 'DOCTOR_PROFILE_UPDATED' AND entity_id = ?""",
                    Integer.class, pediatrician.profileId())).isEqualTo(1);
        }

        @Test
        void unPacienteNoPuedeEditarPerfilesDeMedico() throws Exception {
            mvc.perform(put("/api/v1/doctors/me").header("Authorization", patient.bearer())
                            .contentType(MediaType.APPLICATION_JSON).content("{\"consultationMinutes\":20}"))
                    .andExpect(status().isForbidden());
        }
    }

    // =============================================================== agenda del médico

    @Nested
    class Agenda {

        @Test
        void creaFranjaYApareceEnElPerfilPublico() throws Exception {
            TestAccount doctor = users.doctor("Agenda", "Visible", "Neurología");

            long id = body(createSchedule(doctor, 2, "08:00", "12:00", 30).andExpect(status().isCreated())
                    .andExpect(jsonPath("$.startTime").value("08:00"))).get("id").asLong();

            // La hora se guarda tal cual en la BD (sin desplazamiento por zona horaria de la JVM)
            assertThat(jdbc.queryForObject("SELECT start_time::text FROM schedules WHERE id = ?", String.class, id))
                    .isEqualTo("08:00:00");

            mvc.perform(get("/api/v1/doctors/" + doctor.profileId()).header("Authorization", patient.bearer()))
                    .andExpect(jsonPath("$.weeklySchedule[0].dayOfWeek").value(2))
                    .andExpect(jsonPath("$.weeklySchedule[0].endTime").value("12:00"));
        }

        @Test
        void franjasSolapadasDan409() throws Exception {
            TestAccount doctor = users.doctor("Agenda", "Solapada", "Neurología");
            createSchedule(doctor, 1, "08:00", "12:00", 30).andExpect(status().isCreated());

            createSchedule(doctor, 1, "11:00", "14:00", 30)
                    .andExpect(status().isConflict())
                    .andExpect(jsonPath("$.detail").value("La franja se solapa con otro horario activo del médico."));
            // Contigua: permitida
            createSchedule(doctor, 1, "12:00", "14:00", 30).andExpect(status().isCreated());
        }

        @Test
        void editarHaciaUnSolapamientoTambienDa409() throws Exception {
            TestAccount doctor = users.doctor("Agenda", "Editada", "Neurología");
            createSchedule(doctor, 3, "08:00", "10:00", 30).andExpect(status().isCreated());
            long second = body(createSchedule(doctor, 3, "14:00", "16:00", 30)).get("id").asLong();

            mvc.perform(put("/api/v1/doctors/me/schedules/" + second).header("Authorization", doctor.bearer())
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(scheduleJson(3, "09:00", "11:00", 30)))
                    .andExpect(status().isConflict());
        }

        @Test
        void validaRangoYDuracionDelTurno() throws Exception {
            TestAccount doctor = users.doctor("Agenda", "Invalida", "Neurología");

            createSchedule(doctor, 4, "12:00", "08:00", 30)
                    .andExpect(status().isUnprocessableEntity())
                    .andExpect(jsonPath("$.detail").value("La hora de fin debe ser posterior a la de inicio."));
            createSchedule(doctor, 4, "08:00", "08:20", 30)
                    .andExpect(status().isUnprocessableEntity())
                    .andExpect(jsonPath("$.detail").value("La franja debe durar al menos un turno completo."));
            createSchedule(doctor, 9, "08:00", "12:00", 30)
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.errors[0].field").value("dayOfWeek"));
        }

        @Test
        void noPuedeModificarNiBorrarFranjasDeOtroMedico() throws Exception {
            TestAccount owner = users.doctor("Agenda", "Dueno", "Neurología");
            TestAccount intruder = users.doctor("Agenda", "Intruso", "Neurología");
            long scheduleId = body(createSchedule(owner, 5, "08:00", "12:00", 30)).get("id").asLong();

            mvc.perform(put("/api/v1/doctors/me/schedules/" + scheduleId).header("Authorization", intruder.bearer())
                            .contentType(MediaType.APPLICATION_JSON).content(scheduleJson(5, "09:00", "12:00", 30)))
                    .andExpect(status().isNotFound());
            mvc.perform(delete("/api/v1/doctors/me/schedules/" + scheduleId).header("Authorization", intruder.bearer()))
                    .andExpect(status().isNotFound());

            mvc.perform(delete("/api/v1/doctors/me/schedules/" + scheduleId).header("Authorization", owner.bearer()))
                    .andExpect(status().isNoContent());
        }

        @Test
        void pacienteNoGestionaAgendas() throws Exception {
            createSchedule(patient, 1, "08:00", "12:00", 30).andExpect(status().isForbidden());
        }

        @Test
        void bloqueosYFranjasExtra() throws Exception {
            TestAccount doctor = users.doctor("Agenda", "Bloqueos", "Neurología");
            LocalDate tomorrow = LocalDate.now(ZoneId.of("America/Bogota")).plusDays(1);

            createAvailability(doctor, Map.of("date", tomorrow.toString(), "type", "BLOCKED", "reason", "Congreso"))
                    .andExpect(status().isCreated())
                    .andExpect(jsonPath("$.wholeDay").value(true));

            createAvailability(doctor, Map.of("date", tomorrow.toString(), "type", "EXTRA"))
                    .andExpect(status().isUnprocessableEntity());

            createAvailability(doctor, Map.of("date", tomorrow.toString(), "type", "EXTRA",
                    "startTime", "18:00", "endTime", "20:00", "slotMinutes", 30))
                    .andExpect(status().isCreated())
                    .andExpect(jsonPath("$.wholeDay").value(false));

            createAvailability(doctor, Map.of("date", tomorrow.minusDays(3).toString(), "type", "BLOCKED"))
                    .andExpect(status().isUnprocessableEntity())
                    .andExpect(jsonPath("$.detail").value("No se pueden registrar excepciones en fechas pasadas."));

            JsonNode list = body(mvc.perform(get("/api/v1/doctors/me/availability")
                    .header("Authorization", doctor.bearer())));
            assertThat(list).hasSize(2);

            TestAccount other = users.doctor("Agenda", "Ajeno", "Neurología");
            mvc.perform(delete("/api/v1/doctors/me/availability/" + list.get(0).get("id").asLong())
                            .header("Authorization", other.bearer()))
                    .andExpect(status().isNotFound());
        }
    }

    // =============================================================== helpers

    private ResultActions createSchedule(TestAccount account, int day, String start, String end, int slot)
            throws Exception {
        return mvc.perform(post("/api/v1/doctors/me/schedules").header("Authorization", account.bearer())
                .contentType(MediaType.APPLICATION_JSON).content(scheduleJson(day, start, end, slot)));
    }

    private ResultActions createAvailability(TestAccount account, Map<String, Object> body) throws Exception {
        return mvc.perform(post("/api/v1/doctors/me/availability").header("Authorization", account.bearer())
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
    }

    private String scheduleJson(int day, String start, String end, int slot) throws Exception {
        return json.writeValueAsString(Map.of("dayOfWeek", day, "startTime", start, "endTime", end,
                "slotMinutes", slot));
    }

    private long specialtyId(String name) {
        return jdbc.queryForObject("SELECT id FROM specialties WHERE name = ?", Long.class, name);
    }

    private JsonNode body(ResultActions result) throws Exception {
        return json.readTree(result.andReturn().getResponse().getContentAsString());
    }

    private static JsonNode find(JsonNode array, String field, String value) {
        for (JsonNode node : array) {
            if (value.equals(node.get(field).asText())) {
                return node;
            }
        }
        throw new AssertionError("No se encontró " + field + "=" + value);
    }
}
