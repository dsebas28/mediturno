package com.mediturno.patients.controller;

import com.mediturno.patients.dto.PatientProfileResponse;
import com.mediturno.patients.dto.UpdatePatientProfileRequest;
import com.mediturno.patients.service.PatientService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Pacientes", description = "Perfil del paciente autenticado")
@RestController
@RequestMapping("/api/v1/patients")
@PreAuthorize("hasRole('PATIENT')")
@RequiredArgsConstructor
public class PatientController {

    private final PatientService patientService;

    @Operation(summary = "Mi perfil")
    @GetMapping("/me")
    public PatientProfileResponse me() {
        return patientService.getMyProfile();
    }

    @Operation(summary = "Actualizar mi perfil", description = "El documento de identidad no es editable.")
    @PutMapping("/me")
    public PatientProfileResponse update(@Valid @RequestBody UpdatePatientProfileRequest request) {
        return patientService.updateMyProfile(request);
    }
}
