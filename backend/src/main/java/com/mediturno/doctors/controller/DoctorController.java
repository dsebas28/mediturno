package com.mediturno.doctors.controller;

import com.mediturno.common.dto.PageResponse;
import com.mediturno.doctors.dto.DoctorDetailResponse;
import com.mediturno.doctors.dto.DoctorProfileResponse;
import com.mediturno.doctors.dto.DoctorSummaryResponse;
import com.mediturno.doctors.dto.UpdateDoctorProfileRequest;
import com.mediturno.doctors.service.DoctorService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Size;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Médicos", description = "Buscador y perfiles de médicos")
@Validated
@RestController
@RequestMapping("/api/v1/doctors")
@RequiredArgsConstructor
public class DoctorController {

    private final DoctorService doctorService;

    @Operation(summary = "Buscar médicos activos", description = "Filtra por especialidad y por nombre. Paginado.")
    @GetMapping
    public PageResponse<DoctorSummaryResponse> search(
            @Parameter(description = "Id de especialidad") @RequestParam(required = false) Long specialtyId,
            @Parameter(description = "Texto a buscar en nombre o apellido")
            @RequestParam(required = false) @Size(max = 100, message = "La búsqueda admite máximo 100 caracteres")
            String q,
            @PageableDefault(size = 20, sort = {"lastName", "firstName"}, direction = Sort.Direction.ASC)
            Pageable pageable) {
        return doctorService.search(specialtyId, q, limit(pageable));
    }

    @Operation(summary = "Perfil público de un médico, con su horario semanal vigente")
    @GetMapping("/{id}")
    public DoctorDetailResponse get(@PathVariable Long id) {
        return doctorService.getPublicProfile(id);
    }

    @Operation(summary = "Mi perfil profesional (médico)")
    @PreAuthorize("hasRole('DOCTOR')")
    @GetMapping("/me")
    public DoctorProfileResponse me() {
        return doctorService.getMyProfile();
    }

    @Operation(summary = "Actualizar mi perfil profesional (médico)")
    @PreAuthorize("hasRole('DOCTOR')")
    @PutMapping("/me")
    public DoctorProfileResponse updateMe(@Valid @RequestBody UpdateDoctorProfileRequest request) {
        return doctorService.updateMyProfile(request);
    }

    /** Evita páginas enormes solicitadas por el cliente. */
    private static Pageable limit(Pageable pageable) {
        return pageable.getPageSize() > 50
                ? org.springframework.data.domain.PageRequest.of(pageable.getPageNumber(), 50, pageable.getSort())
                : pageable;
    }
}
