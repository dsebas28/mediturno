package com.mediturno.appointments.dto;

import com.mediturno.patients.entity.DocumentType;
import java.time.Instant;

/** Paciente atendido (o por atender) por el médico autenticado. */
public record DoctorPatientResponse(
        Long id,
        String firstName,
        String lastName,
        DocumentType documentType,
        String documentNumber,
        String phone,
        long appointments,
        Instant lastAppointmentAt) {
}
