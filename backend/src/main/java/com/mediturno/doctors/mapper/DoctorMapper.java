package com.mediturno.doctors.mapper;

import com.mediturno.doctors.dto.DoctorDetailResponse;
import com.mediturno.doctors.dto.DoctorProfileResponse;
import com.mediturno.doctors.dto.DoctorSummaryResponse;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.schedules.dto.ScheduleResponse;
import com.mediturno.schedules.entity.Schedule;
import com.mediturno.specialties.dto.SpecialtyRef;
import com.mediturno.specialties.entity.Specialty;
import java.util.List;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

/** Conversión entidad → DTO (generada en compilación por MapStruct, sin reflexión). */
@Mapper
public interface DoctorMapper {

    SpecialtyRef toRef(Specialty specialty);

    ScheduleResponse toResponse(Schedule schedule);

    List<ScheduleResponse> toScheduleResponses(List<Schedule> schedules);

    DoctorSummaryResponse toSummary(Doctor doctor);

    DoctorDetailResponse toDetail(Doctor doctor, List<ScheduleResponse> weeklySchedule);

    @Mapping(target = "email", source = "user.email")
    DoctorProfileResponse toProfile(Doctor doctor);
}
