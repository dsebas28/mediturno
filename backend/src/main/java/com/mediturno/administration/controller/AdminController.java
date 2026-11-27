package com.mediturno.administration.controller;

import com.mediturno.administration.dto.AdminDtos.AdminDoctorResponse;
import com.mediturno.administration.dto.AdminDtos.AdminPatientResponse;
import com.mediturno.administration.dto.AdminDtos.AdminSpecialtyResponse;
import com.mediturno.administration.dto.AdminDtos.AdminUserResponse;
import com.mediturno.administration.dto.AdminDtos.CreateDoctorRequest;
import com.mediturno.administration.dto.AdminDtos.CreatePatientRequest;
import com.mediturno.administration.dto.AdminDtos.DashboardResponse;
import com.mediturno.administration.dto.AdminDtos.SpecialtyRequest;
import com.mediturno.administration.dto.AdminDtos.UpdateDoctorRequest;
import com.mediturno.administration.dto.AdminDtos.UpdatePatientAdminRequest;
import com.mediturno.administration.dto.AdminDtos.UserRolesRequest;
import com.mediturno.administration.dto.AdminDtos.UserStatusRequest;
import com.mediturno.administration.service.AdminCatalogService;
import com.mediturno.administration.service.AdminDashboardService;
import com.mediturno.administration.service.AdminUserService;
import com.mediturno.appointments.dto.AppointmentResponse;
import com.mediturno.appointments.entity.AppointmentStatus;
import com.mediturno.appointments.service.AppointmentService;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.users.entity.RoleName;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/**
 * Panel administrativo. Además de la regla por URL ({@code /api/v1/admin/** → ADMIN}), cada
 * endpoint exige el rol con {@code @PreAuthorize} (defensa en profundidad).
 */
@Tag(name = "Administración", description = "Dashboard y gestión de usuarios, médicos, pacientes, especialidades y citas")
@RestController
@RequestMapping("/api/v1/admin")
@PreAuthorize("hasRole('ADMIN')")
@RequiredArgsConstructor
public class AdminController {

    private final AdminDashboardService dashboardService;
    private final AdminUserService userService;
    private final AdminCatalogService catalogService;
    private final AppointmentService appointmentService;

    // ------------------------------------------------------------------ dashboard

    @Operation(summary = "Indicadores: totales, citas por estado, últimos 6 meses y especialidades más solicitadas")
    @GetMapping("/dashboard")
    public DashboardResponse dashboard() {
        return dashboardService.dashboard();
    }

    // ------------------------------------------------------------------ usuarios

    @Operation(summary = "Buscar usuarios por correo y rol")
    @GetMapping("/users")
    public PageResponse<AdminUserResponse> users(@RequestParam(required = false) String q,
                                                 @RequestParam(required = false) RoleName role,
                                                 @RequestParam(defaultValue = "0") int page,
                                                 @RequestParam(defaultValue = "20") int size) {
        return userService.search(q, role, page(page, size, Sort.by("email")));
    }

    @Operation(summary = "Activar o desactivar una cuenta (al desactivar se cierran sus sesiones)")
    @PatchMapping("/users/{id}/status")
    public AdminUserResponse status(@PathVariable Long id, @Valid @RequestBody UserStatusRequest request) {
        return userService.setEnabled(id, request.enabled());
    }

    @Operation(summary = "Levantar un bloqueo temporal por intentos fallidos")
    @PatchMapping("/users/{id}/unlock")
    public AdminUserResponse unlock(@PathVariable Long id) {
        return userService.unlock(id);
    }

    @Operation(summary = "Asignar roles", description = "PATIENT/DOCTOR exigen su perfil. No puedes quitarte tu rol ADMIN.")
    @PutMapping("/users/{id}/roles")
    public AdminUserResponse roles(@PathVariable Long id, @Valid @RequestBody UserRolesRequest request) {
        return userService.updateRoles(id, request.roles());
    }

    // ------------------------------------------------------------------ médicos

    @Operation(summary = "Médicos (activos e inactivos)")
    @GetMapping("/doctors")
    public PageResponse<AdminDoctorResponse> doctors(@RequestParam(required = false) String q,
                                                     @RequestParam(defaultValue = "0") int page,
                                                     @RequestParam(defaultValue = "20") int size) {
        return catalogService.doctors(q, page(page, size, Sort.by("lastName", "firstName")));
    }

    @GetMapping("/doctors/{id}")
    public AdminDoctorResponse doctor(@PathVariable Long id) {
        return catalogService.doctor(id);
    }

    @Operation(summary = "Crear médico (cuenta + perfil profesional)")
    @PostMapping("/doctors")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminDoctorResponse createDoctor(@Valid @RequestBody CreateDoctorRequest request) {
        return catalogService.createDoctor(request);
    }

    @Operation(summary = "Actualizar médico (incluye especialidades y activación)")
    @PutMapping("/doctors/{id}")
    public AdminDoctorResponse updateDoctor(@PathVariable Long id, @Valid @RequestBody UpdateDoctorRequest request) {
        return catalogService.updateDoctor(id, request);
    }

    // ------------------------------------------------------------------ pacientes

    @Operation(summary = "Pacientes (búsqueda por nombre, documento o correo)")
    @GetMapping("/patients")
    public PageResponse<AdminPatientResponse> patients(@RequestParam(required = false) String q,
                                                       @RequestParam(defaultValue = "0") int page,
                                                       @RequestParam(defaultValue = "20") int size) {
        return catalogService.patients(q, page(page, size, Sort.by("lastName", "firstName")));
    }

    @GetMapping("/patients/{id}")
    public AdminPatientResponse patient(@PathVariable Long id) {
        return catalogService.patient(id);
    }

    @Operation(summary = "Registrar paciente (alta asistida, con autorización de datos)")
    @PostMapping("/patients")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminPatientResponse createPatient(@Valid @RequestBody CreatePatientRequest request) {
        return catalogService.createPatient(request);
    }

    @Operation(summary = "Actualizar paciente (incluye corrección de documento y activación)")
    @PutMapping("/patients/{id}")
    public AdminPatientResponse updatePatient(@PathVariable Long id, @Valid @RequestBody UpdatePatientAdminRequest request) {
        return catalogService.updatePatient(id, request);
    }

    // ------------------------------------------------------------------ especialidades

    @Operation(summary = "Especialidades (todas, con número de médicos)")
    @GetMapping("/specialties")
    public List<AdminSpecialtyResponse> specialties() {
        return catalogService.specialties();
    }

    @PostMapping("/specialties")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminSpecialtyResponse createSpecialty(@Valid @RequestBody SpecialtyRequest request) {
        return catalogService.createSpecialty(request);
    }

    @PutMapping("/specialties/{id}")
    public AdminSpecialtyResponse updateSpecialty(@PathVariable Long id, @Valid @RequestBody SpecialtyRequest request) {
        return catalogService.updateSpecialty(id, request);
    }

    // ------------------------------------------------------------------ citas

    @Operation(summary = "Citas con filtros", description = "Fechas en hora local; q busca en nombre o documento del paciente.")
    @GetMapping("/appointments")
    public PageResponse<AppointmentResponse> appointments(@RequestParam(required = false) AppointmentStatus status,
                                                          @RequestParam(required = false) Long doctorId,
                                                          @RequestParam(required = false) LocalDate from,
                                                          @RequestParam(required = false) LocalDate to,
                                                          @RequestParam(required = false) String q,
                                                          @RequestParam(defaultValue = "0") int page,
                                                          @RequestParam(defaultValue = "20") int size) {
        return appointmentService.adminSearch(status, doctorId, from, to, q,
                page(page, size, Sort.by(Sort.Direction.DESC, "startAt")));
    }

    private static Pageable page(int page, int size, Sort sort) {
        return PageRequest.of(Math.max(page, 0), Math.clamp(size, 1, 50), sort);
    }
}
