package com.mediturno.specialties.controller;

import com.mediturno.specialties.dto.SpecialtyResponse;
import com.mediturno.specialties.repository.SpecialtyRepository;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Especialidades")
@RestController
@RequestMapping("/api/v1/specialties")
@RequiredArgsConstructor
public class SpecialtyController {

    private final SpecialtyRepository specialties;

    @Operation(summary = "Especialidades activas con el número de médicos disponibles")
    @GetMapping
    @Transactional(readOnly = true)
    public List<SpecialtyResponse> list() {
        return specialties.findActiveWithDoctorCount();
    }
}
