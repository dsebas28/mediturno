package com.mediturno.doctors.service;

import com.mediturno.common.audit.Audited;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.config.AppProperties;
import com.mediturno.doctors.dto.DoctorDetailResponse;
import com.mediturno.doctors.dto.DoctorProfileResponse;
import com.mediturno.doctors.dto.DoctorSummaryResponse;
import com.mediturno.doctors.dto.UpdateDoctorProfileRequest;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.doctors.mapper.DoctorMapper;
import com.mediturno.doctors.repository.DoctorRepository;
import com.mediturno.doctors.repository.DoctorSpecifications;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.schedules.repository.ScheduleRepository;
import com.mediturno.security.CurrentUser;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DoctorService {

    private final DoctorRepository doctors;
    private final ScheduleRepository schedules;
    private final DoctorMapper mapper;
    private final CurrentUser currentUser;
    private final AppProperties appProperties;
    private final Clock clock;

    @Transactional(readOnly = true)
    public PageResponse<DoctorSummaryResponse> search(Long specialtyId, String text, Pageable pageable) {
        return PageResponse.from(doctors.findAll(DoctorSpecifications.search(specialtyId, text), pageable),
                mapper::toSummary);
    }

    @Transactional(readOnly = true)
    public DoctorDetailResponse getPublicProfile(Long id) {
        Doctor doctor = doctors.findByIdAndActiveTrue(id).orElseThrow(() -> new ResourceNotFoundException("Médico"));
        return mapper.toDetail(doctor, mapper.toScheduleResponses(schedules.findCurrent(id, today())));
    }

    @Transactional(readOnly = true)
    public DoctorProfileResponse getMyProfile() {
        return mapper.toProfile(currentDoctor());
    }

    @Transactional
    @Audited(action = "DOCTOR_PROFILE_UPDATED", entityType = "Doctor", entityId = "#result.id()")
    public DoctorProfileResponse updateMyProfile(UpdateDoctorProfileRequest request) {
        Doctor doctor = currentDoctor();
        doctor.updateProfile(request.bio(), request.phone(), (short) request.consultationMinutes());
        return mapper.toProfile(doctor);
    }

    /** Médico asociado al usuario autenticado. Los endpoints {@code /me} ya exigen ROLE_DOCTOR. */
    public Doctor currentDoctor() {
        return doctors.findByUserId(currentUser.require().id())
                .orElseThrow(() -> new ResourceNotFoundException("Perfil de médico"));
    }

    private LocalDate today() {
        return LocalDate.now(clock.withZone(ZoneId.of(appProperties.timezone())));
    }
}
