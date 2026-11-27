package com.mediturno.appointments.controller;

import com.mediturno.appointments.dto.AppointmentResponse;
import com.mediturno.appointments.dto.AvailabilityDayResponse;
import com.mediturno.appointments.dto.DoctorPatientResponse;
import com.mediturno.appointments.service.AppointmentService;
import com.mediturno.appointments.service.AvailabilityService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Agenda y disponibilidad")
@RestController
@RequestMapping("/api/v1/doctors")
@RequiredArgsConstructor
public class DoctorAgendaAppointmentsController {

    private final AvailabilityService availabilityService;
    private final AppointmentService appointmentService;

    @Operation(summary = "Turnos libres de un médico",
            description = "Por día (hora local). Máximo 31 días por consulta y dentro del horizonte de reservas.")
    @GetMapping("/{id}/availability")
    public List<AvailabilityDayResponse> availability(@PathVariable Long id,
                                                      @RequestParam(required = false) LocalDate from,
                                                      @RequestParam(required = false) LocalDate to) {
        return availabilityService.availabilityOf(id, from, to);
    }

    @Operation(summary = "Mi agenda (médico)", description = "Citas entre dos fechas; por defecto, los próximos 7 días.")
    @PreAuthorize("hasRole('DOCTOR')")
    @GetMapping("/me/appointments")
    public List<AppointmentResponse> agenda(@RequestParam(required = false) LocalDate from,
                                            @RequestParam(required = false) LocalDate to) {
        return appointmentService.doctorAgenda(from, to);
    }

    @Operation(summary = "Mis pacientes (médico)", description = "Pacientes con citas no canceladas conmigo.")
    @PreAuthorize("hasRole('DOCTOR')")
    @GetMapping("/me/patients")
    public List<DoctorPatientResponse> patients() {
        return appointmentService.myPatients();
    }
}
