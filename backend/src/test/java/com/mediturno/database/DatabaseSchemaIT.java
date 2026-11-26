package com.mediturno.database;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.mediturno.support.IntegrationTest;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import org.assertj.core.api.ThrowableAssert.ThrowingCallable;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

/**
 * Valida el esquema creado por Flyway contra PostgreSQL real: tablas, datos de referencia
 * y, sobre todo, las restricciones que protegen la integridad de la agenda.
 * Cada prueba corre en una transacción que se revierte al terminar.
 */
@IntegrationTest
@Transactional
class DatabaseSchemaIT {

    private static final String EXCLUSION_VIOLATION = "23P01";
    private static final String CHECK_VIOLATION = "23514";
    private static final String UNIQUE_VIOLATION = "23505";

    private static final OffsetDateTime NINE_AM = OffsetDateTime.of(2030, 3, 4, 14, 0, 0, 0, ZoneOffset.UTC);

    @Autowired
    private JdbcTemplate jdbc;

    private long doctorId;
    private long otherDoctorId;
    private long patientId;
    private long otherPatientId;
    private long specialtyId;

    @BeforeEach
    void createFixtures() {
        specialtyId = jdbc.queryForObject("SELECT id FROM specialties WHERE name = 'Medicina General'", Long.class);
        doctorId = insertDoctor("doc1@test.local", "RM-T-1");
        otherDoctorId = insertDoctor("doc2@test.local", "RM-T-2");
        patientId = insertPatient("pac1@test.local", "900001");
        otherPatientId = insertPatient("pac2@test.local", "900002");
    }

    // ---------------------------------------------------------------- estructura

    @Test
    void allExpectedTablesExist() {
        List<String> tables = jdbc.queryForList(
                "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'", String.class);

        assertThat(tables).contains(
                "users", "roles", "user_roles", "patients", "doctors", "specialties", "doctor_specialties",
                "schedules", "availability", "appointments", "notifications", "medical_records", "audit_logs",
                "refresh_tokens", "password_reset_tokens", "device_tokens", "notification_preferences");
    }

    @Test
    void referenceDataIsSeededAndNoUsersAreCreated() {
        assertThat(jdbc.queryForList("SELECT name FROM roles", String.class))
                .containsExactlyInAnyOrder("ROLE_PATIENT", "ROLE_DOCTOR", "ROLE_ADMIN");
        assertThat(jdbc.queryForObject("SELECT count(*) FROM specialties", Integer.class)).isEqualTo(10);
        // Los datos ficticios de db/dev no deben cargarse fuera del perfil dev
        assertThat(jdbc.queryForObject(
                "SELECT count(*) FROM users WHERE email LIKE '%@mediturno.dev'", Integer.class)).isZero();
    }

    @Test
    void emailIsUniqueIgnoringCase() {
        assertSqlState(UNIQUE_VIOLATION, () -> insertUser("DOC1@TEST.LOCAL"));
    }

    // ---------------------------------------------------------------- anti doble reserva

    @Test
    void doctorCannotHaveTwoActiveOverlappingAppointments() {
        insertAppointment(patientId, doctorId, NINE_AM, 30, "PENDING");

        assertSqlState(EXCLUSION_VIOLATION,
                () -> insertAppointment(otherPatientId, doctorId, NINE_AM.plusMinutes(15), 30, "CONFIRMED"));
    }

    @Test
    void sameSlotIsRejectedEvenWhenBothArePending() {
        insertAppointment(patientId, doctorId, NINE_AM, 30, "PENDING");

        assertSqlState(EXCLUSION_VIOLATION,
                () -> insertAppointment(otherPatientId, doctorId, NINE_AM, 30, "PENDING"));
    }

    @Test
    void contiguousAppointmentsAreAllowed() {
        insertAppointment(patientId, doctorId, NINE_AM, 30, "CONFIRMED");
        insertAppointment(otherPatientId, doctorId, NINE_AM.plusMinutes(30), 30, "PENDING");

        assertThat(countAppointments(doctorId)).isEqualTo(2);
    }

    @Test
    void cancelledAppointmentReleasesTheSlot() {
        long first = insertAppointment(patientId, doctorId, NINE_AM, 30, "PENDING");
        jdbc.update("UPDATE appointments SET status = 'CANCELLED', cancelled_at = now() WHERE id = ?", first);

        insertAppointment(otherPatientId, doctorId, NINE_AM, 30, "PENDING");

        assertThat(countAppointments(doctorId)).isEqualTo(2);
    }

    @Test
    void reactivatingACancelledAppointmentOverAnOccupiedSlotIsRejected() {
        long cancelled = insertAppointment(patientId, doctorId, NINE_AM, 30, "PENDING");
        jdbc.update("UPDATE appointments SET status = 'CANCELLED', cancelled_at = now() WHERE id = ?", cancelled);
        insertAppointment(otherPatientId, doctorId, NINE_AM, 30, "CONFIRMED");

        assertSqlState(EXCLUSION_VIOLATION,
                () -> jdbc.update("UPDATE appointments SET status = 'PENDING' WHERE id = ?", cancelled));
    }

    @Test
    void patientCannotBeInTwoActiveAppointmentsAtTheSameTime() {
        insertAppointment(patientId, doctorId, NINE_AM, 30, "CONFIRMED");

        assertSqlState(EXCLUSION_VIOLATION,
                () -> insertAppointment(patientId, otherDoctorId, NINE_AM.plusMinutes(10), 30, "PENDING"));
    }

    @Test
    void appointmentMustEndAfterItStarts() {
        assertSqlState(CHECK_VIOLATION, () -> insertAppointment(patientId, doctorId, NINE_AM, 0, "PENDING"));
    }

    @Test
    void cancelledAppointmentRequiresCancellationDate() {
        assertSqlState(CHECK_VIOLATION, () -> insertAppointment(patientId, doctorId, NINE_AM, 30, "CANCELLED"));
    }

    @Test
    void unknownStatusIsRejected() {
        assertSqlState(CHECK_VIOLATION, () -> insertAppointment(patientId, doctorId, NINE_AM, 30, "BOOKED"));
    }

    // ---------------------------------------------------------------- horarios

    @Test
    void overlappingActiveSchedulesForTheSameDayAreRejected() {
        insertSchedule(doctorId, 1, "08:00", "12:00", "2030-01-01", null);

        assertSqlState(EXCLUSION_VIOLATION,
                () -> insertSchedule(doctorId, 1, "11:00", "13:00", "2030-06-01", null));
    }

    @Test
    void schedulesThatDoNotOverlapInTimeOrValidityAreAllowed() {
        insertSchedule(doctorId, 1, "08:00", "12:00", "2030-01-01", "2030-06-30");
        insertSchedule(doctorId, 1, "12:00", "16:00", "2030-01-01", "2030-06-30"); // contigua en hora
        insertSchedule(doctorId, 1, "08:00", "12:00", "2030-07-01", null);         // otra vigencia
        insertSchedule(doctorId, 2, "08:00", "12:00", "2030-01-01", null);         // otro día

        assertThat(jdbc.queryForObject(
                "SELECT count(*) FROM schedules WHERE doctor_id = ?", Integer.class, doctorId)).isEqualTo(4);
    }

    @Test
    void extraAvailabilityRequiresTimesAndSlotLength() {
        assertSqlState(CHECK_VIOLATION, () -> jdbc.update(
                "INSERT INTO availability (doctor_id, date, type) VALUES (?, DATE '2030-03-04', 'EXTRA')", doctorId));
    }

    // ---------------------------------------------------------------- helpers

    private long insertUser(String email) {
        return jdbc.queryForObject(
                "INSERT INTO users (email, password_hash) VALUES (?, 'x') RETURNING id", Long.class, email);
    }

    private long insertDoctor(String email, String license) {
        long userId = insertUser(email);
        return jdbc.queryForObject("""
                INSERT INTO doctors (user_id, first_name, last_name, license_number)
                VALUES (?, 'Test', 'Doctor', ?) RETURNING id""", Long.class, userId, license);
    }

    private long insertPatient(String email, String document) {
        long userId = insertUser(email);
        return jdbc.queryForObject("""
                INSERT INTO patients (user_id, first_name, last_name, document_type, document_number)
                VALUES (?, 'Test', 'Paciente', 'CC', ?) RETURNING id""", Long.class, userId, document);
    }

    private long insertAppointment(long patient, long doctor, OffsetDateTime start, int minutes, String status) {
        return jdbc.queryForObject("""
                INSERT INTO appointments (patient_id, doctor_id, specialty_id, start_at, end_at, status)
                VALUES (?, ?, ?, ?, ?, ?) RETURNING id""", Long.class,
                patient, doctor, specialtyId, start, start.plusMinutes(minutes), status);
    }

    private void insertSchedule(long doctor, int day, String start, String end, String from, String to) {
        jdbc.update("""
                INSERT INTO schedules (doctor_id, day_of_week, start_time, end_time, slot_minutes, valid_from, valid_to)
                VALUES (?, ?, ?::time, ?::time, 30, ?::date, ?::date)""", doctor, day, start, end, from, to);
    }

    private int countAppointments(long doctor) {
        return jdbc.queryForObject("SELECT count(*) FROM appointments WHERE doctor_id = ?", Integer.class, doctor);
    }

    /** Verifica el SQLSTATE de PostgreSQL para no depender de la traducción de excepciones de Spring. */
    private static void assertSqlState(String expectedState, ThrowingCallable action) {
        assertThatThrownBy(action)
                .satisfies(ex -> assertThat(findSqlState(ex)).isEqualTo(expectedState));
    }

    private static String findSqlState(Throwable ex) {
        for (Throwable t = ex; t != null; t = t.getCause()) {
            if (t instanceof SQLException sql && sql.getSQLState() != null) {
                return sql.getSQLState();
            }
        }
        return null;
    }
}
