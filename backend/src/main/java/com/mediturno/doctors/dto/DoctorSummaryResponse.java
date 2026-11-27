package com.mediturno.doctors.dto;

import com.mediturno.specialties.dto.SpecialtyRef;
import java.util.List;

/** Médico en listados y resultados de búsqueda. No expone datos de contacto. */
public record DoctorSummaryResponse(
        Long id,
        String firstName,
        String lastName,
        String photoUrl,
        int consultationMinutes,
        List<SpecialtyRef> specialties) {
}
