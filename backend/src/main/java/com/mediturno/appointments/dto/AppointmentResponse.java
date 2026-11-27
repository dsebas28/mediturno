package com.mediturno.appointments.dto;

import com.mediturno.appointments.entity.AppointmentStatus;
import com.mediturno.patients.entity.DocumentType;
import java.time.LocalDate;
import java.time.OffsetDateTime;

/**
 * Cita vista por un usuario concreto. {@code actions} indica qué puede hacer ESE usuario ahora
 * (el servidor lo vuelve a validar al ejecutar la acción).
 */
public record AppointmentResponse(
        Long id,
        AppointmentStatus status,
        OffsetDateTime startAt,
        OffsetDateTime endAt,
        String reason,
        String cancellationReason,
        String cancelledBy,
        Long rescheduledFromId,
        boolean hasMedicalRecord,
        DoctorRef doctor,
        SpecialtyRef specialty,
        PatientRef patient,
        Actions actions) {

    public record DoctorRef(Long id, String firstName, String lastName) {
    }

    public record SpecialtyRef(Long id, String name, String icon) {
    }

    /** Datos del paciente necesarios para la atención (visibles para el titular, su médico y el admin). */
    public record PatientRef(Long id, String firstName, String lastName, DocumentType documentType,
                             String documentNumber, LocalDate birthDate, String phone, String eps) {
    }

    public record Actions(boolean canCancel, boolean canReschedule, boolean canConfirm,
                          boolean canComplete, boolean canMarkNoShow) {
    }
}
