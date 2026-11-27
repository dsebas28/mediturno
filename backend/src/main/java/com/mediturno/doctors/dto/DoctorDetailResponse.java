package com.mediturno.doctors.dto;

import com.mediturno.schedules.dto.ScheduleResponse;
import com.mediturno.specialties.dto.SpecialtyRef;
import java.util.List;

/**
 * Perfil público del médico (lo que ve un paciente). Incluye el registro profesional, que es
 * información pública en Colombia, pero NO el teléfono ni el correo personal.
 */
public record DoctorDetailResponse(
        Long id,
        String firstName,
        String lastName,
        String licenseNumber,
        String bio,
        String photoUrl,
        int consultationMinutes,
        List<SpecialtyRef> specialties,
        List<ScheduleResponse> weeklySchedule) {
}
