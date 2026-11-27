package com.mediturno.exceptions;

import java.sql.SQLException;
import java.util.Map;
import java.util.Optional;
import org.springframework.dao.DataIntegrityViolationException;

/**
 * Traduce violaciones de restricciones de PostgreSQL a errores de la API.
 *
 * <p>Los servicios validan las reglas antes de escribir, pero la base de datos es la última
 * línea de defensa (p. ej. dos reservas simultáneas del mismo horario). Este mapeo garantiza
 * que, si la restricción salta, el cliente recibe un 409 significativo y no un 500.</p>
 */
public final class DatabaseConstraintMapper {

    static final String EXCLUSION_VIOLATION = "23P01";
    static final String UNIQUE_VIOLATION = "23505";

    private record Mapping(ErrorCode code, String message) {
    }

    /** Restricciones conocidas (nombres definidos en las migraciones Flyway). */
    private static final Map<String, Mapping> KNOWN_CONSTRAINTS = Map.of(
            "ex_appointments_doctor_overlap",
            new Mapping(ErrorCode.SLOT_UNAVAILABLE, "El horario seleccionado ya no está disponible."),
            "ex_appointments_patient_overlap",
            new Mapping(ErrorCode.SLOT_UNAVAILABLE, "Ya tienes otra cita activa en ese horario."),
            "ex_schedules_overlap",
            new Mapping(ErrorCode.DUPLICATE_RESOURCE, "La franja se solapa con otro horario activo del médico."),
            "uq_users_email_lower",
            new Mapping(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una cuenta registrada con ese correo."),
            "uq_patients_document",
            new Mapping(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un paciente con ese documento."),
            "uq_doctors_license",
            new Mapping(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un médico con ese registro profesional."),
            "uq_specialties_name_lower",
            new Mapping(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una especialidad con ese nombre."));

    private DatabaseConstraintMapper() {
    }

    public static ApiException toApiException(DataIntegrityViolationException ex) {
        Optional<Mapping> known = constraintName(ex).map(KNOWN_CONSTRAINTS::get);
        if (known.isPresent()) {
            return new ConflictException(known.get().code(), known.get().message());
        }
        String sqlState = sqlState(ex);
        if (EXCLUSION_VIOLATION.equals(sqlState) || UNIQUE_VIOLATION.equals(sqlState)) {
            return new ConflictException(ErrorCode.DUPLICATE_RESOURCE);
        }
        // FK / CHECK / NOT NULL: datos inconsistentes que la validación de entrada no detectó
        return new BusinessRuleException("No fue posible guardar la información: los datos son inconsistentes.");
    }

    /**
     * Nombre de la restricción violada. Se toma primero del driver de PostgreSQL (campo estructurado
     * del protocolo, independiente del idioma del servidor) porque Hibernate no lo extrae para las
     * violaciones de exclusión (23P01), justamente las que impiden reservas duplicadas.
     */
    static Optional<String> constraintName(Throwable ex) {
        for (Throwable t = ex; t != null; t = t.getCause()) {
            if (t instanceof org.postgresql.util.PSQLException psql
                    && psql.getServerErrorMessage() != null
                    && psql.getServerErrorMessage().getConstraint() != null) {
                return Optional.of(psql.getServerErrorMessage().getConstraint().toLowerCase());
            }
        }
        for (Throwable t = ex; t != null; t = t.getCause()) {
            if (t instanceof org.hibernate.exception.ConstraintViolationException cve && cve.getConstraintName() != null) {
                return Optional.of(cve.getConstraintName().toLowerCase());
            }
        }
        return Optional.empty();
    }

    static String sqlState(Throwable ex) {
        for (Throwable t = ex; t != null; t = t.getCause()) {
            if (t instanceof SQLException sql && sql.getSQLState() != null) {
                return sql.getSQLState();
            }
        }
        return null;
    }
}
