package com.mediturno.doctors.dto;

import com.mediturno.specialties.dto.SpecialtyRef;
import java.util.List;

/** Perfil completo del médico autenticado (incluye sus datos de contacto). */
public record DoctorProfileResponse(
        Long id,
        String email,
        String firstName,
        String lastName,
        String licenseNumber,
        String bio,
        String phone,
        String photoUrl,
        int consultationMinutes,
        List<SpecialtyRef> specialties) {
}
