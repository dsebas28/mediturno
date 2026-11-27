package com.mediturno.schedules.controller;

import com.mediturno.schedules.dto.AvailabilityRequest;
import com.mediturno.schedules.dto.AvailabilityResponse;
import com.mediturno.schedules.dto.ScheduleRequest;
import com.mediturno.schedules.dto.ScheduleResponse;
import com.mediturno.schedules.service.DoctorAgendaService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Agenda del médico", description = "Horarios semanales y excepciones del médico autenticado")
@RestController
@RequestMapping("/api/v1/doctors/me")
@PreAuthorize("hasRole('DOCTOR')")
@RequiredArgsConstructor
public class DoctorAgendaController {

    private final DoctorAgendaService agendaService;

    @Operation(summary = "Mis franjas semanales")
    @GetMapping("/schedules")
    public List<ScheduleResponse> schedules() {
        return agendaService.mySchedules();
    }

    @Operation(summary = "Crear franja semanal", description = "409 si se solapa con otra franja activa del mismo día")
    @PostMapping("/schedules")
    @ResponseStatus(HttpStatus.CREATED)
    public ScheduleResponse createSchedule(@Valid @RequestBody ScheduleRequest request) {
        return agendaService.createSchedule(request);
    }

    @Operation(summary = "Modificar franja semanal")
    @PutMapping("/schedules/{id}")
    public ScheduleResponse updateSchedule(@PathVariable Long id, @Valid @RequestBody ScheduleRequest request) {
        return agendaService.updateSchedule(id, request);
    }

    @Operation(summary = "Eliminar franja semanal")
    @DeleteMapping("/schedules/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteSchedule(@PathVariable Long id) {
        agendaService.deleteSchedule(id);
    }

    @Operation(summary = "Mis bloqueos y franjas extra", description = "Por defecto, los próximos 90 días")
    @GetMapping("/availability")
    public List<AvailabilityResponse> availability(@RequestParam(required = false) LocalDate from,
                                                   @RequestParam(required = false) LocalDate to) {
        return agendaService.myAvailability(from, to);
    }

    @Operation(summary = "Registrar bloqueo o franja extra")
    @PostMapping("/availability")
    @ResponseStatus(HttpStatus.CREATED)
    public AvailabilityResponse createAvailability(@Valid @RequestBody AvailabilityRequest request) {
        return agendaService.createAvailability(request);
    }

    @Operation(summary = "Eliminar bloqueo o franja extra")
    @DeleteMapping("/availability/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteAvailability(@PathVariable Long id) {
        agendaService.deleteAvailability(id);
    }
}
