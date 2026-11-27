package com.mediturno.patients.service;

import com.mediturno.common.audit.Audited;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.patients.dto.PatientProfileResponse;
import com.mediturno.patients.dto.UpdatePatientProfileRequest;
import com.mediturno.patients.entity.Patient;
import com.mediturno.patients.mapper.PatientMapper;
import com.mediturno.patients.repository.PatientRepository;
import com.mediturno.security.CurrentUser;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class PatientService {

    private final PatientRepository patients;
    private final PatientMapper mapper;
    private final CurrentUser currentUser;

    @Transactional(readOnly = true)
    public PatientProfileResponse getMyProfile() {
        return mapper.toProfile(currentPatient());
    }

    @Transactional
    @Audited(action = "PATIENT_PROFILE_UPDATED", entityType = "Patient", entityId = "#result.id()")
    public PatientProfileResponse updateMyProfile(UpdatePatientProfileRequest request) {
        Patient patient = currentPatient();
        patient.updateProfile(request.firstName(), request.lastName(), request.phone(), request.birthDate(),
                request.gender(), request.eps(), request.emergencyContactName(), request.emergencyContactPhone());
        return mapper.toProfile(patient);
    }

    /** Paciente del usuario autenticado. Los endpoints {@code /me} ya exigen ROLE_PATIENT. */
    public Patient currentPatient() {
        return patients.findByUserId(currentUser.require().id())
                .orElseThrow(() -> new ResourceNotFoundException("Perfil de paciente"));
    }
}
