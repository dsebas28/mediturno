package com.mediturno.appointments.dto;

import jakarta.validation.constraints.Size;

/**
 * Registro de la atención. Todos los campos son opcionales, pero si se envía cualquier dato
 * clínico, el diagnóstico es obligatorio (se valida en el servicio).
 */
public record CompleteRequest(
        @Size(max = 1000, message = "El motivo de consulta admite máximo 1000 caracteres")
        String chiefComplaint,
        @Size(max = 2000, message = "El diagnóstico admite máximo 2000 caracteres")
        String diagnosis,
        @Size(max = 4000, message = "Las notas admiten máximo 4000 caracteres")
        String notes,
        @Size(max = 4000, message = "La fórmula admite máximo 4000 caracteres")
        String prescription) {

    public boolean hasClinicalData() {
        return notBlank(chiefComplaint) || notBlank(diagnosis) || notBlank(notes) || notBlank(prescription);
    }

    private static boolean notBlank(String value) {
        return value != null && !value.isBlank();
    }
}
