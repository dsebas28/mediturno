package com.mediturno.appointments.controller;

import com.mediturno.appointments.dto.AppointmentResponse;
import com.mediturno.appointments.dto.BookAppointmentRequest;
import com.mediturno.appointments.dto.CancelRequest;
import com.mediturno.appointments.dto.CompleteRequest;
import com.mediturno.appointments.dto.MedicalRecordResponse;
import com.mediturno.appointments.dto.RescheduleRequest;
import com.mediturno.appointments.service.AppointmentService;
import com.mediturno.common.dto.PageResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Citas", description = "Reserva y ciclo de vida de las citas médicas")
@RestController
@RequestMapping("/api/v1/appointments")
@RequiredArgsConstructor
public class AppointmentController {

    private final AppointmentService service;

    @Operation(summary = "Reservar una cita (paciente)",
            description = "El horario debe ser un turno libre. Se vuelve a validar en el servidor con el médico bloqueado.")
    @ApiResponse(responseCode = "201", description = "Cita creada en estado PENDING")
    @ApiResponse(responseCode = "409", description = "SLOT_UNAVAILABLE: el turno ya no está disponible")
    @PreAuthorize("hasRole('PATIENT')")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AppointmentResponse book(@Valid @RequestBody BookAppointmentRequest request) {
        return service.book(request);
    }

    @Operation(summary = "Mis citas (paciente)", description = "scope=upcoming (próximas) o history (historial)")
    @PreAuthorize("hasRole('PATIENT')")
    @GetMapping("/my")
    public PageResponse<AppointmentResponse> mine(
            @Parameter(description = "upcoming | history") @RequestParam(defaultValue = "upcoming") String scope,
            @PageableDefault(size = 20) Pageable pageable) {
        Pageable safe = PageRequest.of(pageable.getPageNumber(), Math.min(pageable.getPageSize(), 50));
        return "history".equalsIgnoreCase(scope) ? service.myHistory(safe) : service.myUpcoming(safe);
    }

    @Operation(summary = "Detalle de una cita", description = "Paciente titular, médico de la cita o administrador.")
    @GetMapping("/{id}")
    public AppointmentResponse get(@PathVariable Long id) {
        return service.get(id);
    }

    @Operation(summary = "Cancelar una cita",
            description = "Paciente (hasta 2 h antes), médico de la cita o administrador.")
    @PatchMapping("/{id}/cancel")
    public AppointmentResponse cancel(@PathVariable Long id, @Valid @RequestBody(required = false) CancelRequest request) {
        return service.cancel(id, request);
    }

    @Operation(summary = "Reprogramar una cita (paciente)",
            description = "Cancela la original y reserva el nuevo turno en una sola transacción.")
    @PreAuthorize("hasRole('PATIENT')")
    @PatchMapping("/{id}/reschedule")
    public AppointmentResponse reschedule(@PathVariable Long id, @Valid @RequestBody RescheduleRequest request) {
        return service.reschedule(id, request);
    }

    @Operation(summary = "Confirmar una cita (médico)")
    @PreAuthorize("hasRole('DOCTOR')")
    @PatchMapping("/{id}/confirm")
    public AppointmentResponse confirm(@PathVariable Long id) {
        return service.confirm(id);
    }

    @Operation(summary = "Registrar la atención (médico)",
            description = "Opcionalmente registra la historia clínica de la cita (diagnóstico obligatorio si se envía).")
    @PreAuthorize("hasRole('DOCTOR')")
    @PatchMapping("/{id}/complete")
    public AppointmentResponse complete(@PathVariable Long id,
                                        @Valid @RequestBody(required = false) CompleteRequest request) {
        return service.complete(id, request);
    }

    @Operation(summary = "Marcar inasistencia (médico)")
    @PreAuthorize("hasRole('DOCTOR')")
    @PatchMapping("/{id}/no-show")
    public AppointmentResponse noShow(@PathVariable Long id) {
        return service.markNoShow(id);
    }

    @Operation(summary = "Historia clínica de la cita",
            description = "Solo el paciente titular y el médico tratante. El administrador recibe 403.")
    @GetMapping("/{id}/medical-record")
    public MedicalRecordResponse medicalRecord(@PathVariable Long id) {
        return service.medicalRecord(id);
    }
}
