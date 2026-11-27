package com.mediturno.patients.dto;

import com.mediturno.patients.entity.DocumentType;
import com.mediturno.patients.entity.Gender;
import java.time.LocalDate;

/** Perfil del paciente autenticado (solo visible para el titular). */
public record PatientProfileResponse(
        Long id,
        String email,
        String firstName,
        String lastName,
        DocumentType documentType,
        String documentNumber,
        LocalDate birthDate,
        String phone,
        Gender gender,
        String eps,
        String emergencyContactName,
        String emergencyContactPhone) {
}
