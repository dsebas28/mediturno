package com.mediturno.appointments.dto;

import java.time.Instant;

public record MedicalRecordResponse(
        Long id,
        Long appointmentId,
        String doctorName,
        String chiefComplaint,
        String diagnosis,
        String notes,
        String prescription,
        Instant createdAt) {
}
