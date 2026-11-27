package com.mediturno.appointments.service;

import com.mediturno.appointments.entity.Appointment;
import com.mediturno.config.AppointmentProperties;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.security.AuthenticatedUser;
import com.mediturno.users.entity.RoleName;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * Relación del usuario autenticado con una cita y lo que puede hacer con ella.
 *
 * <p>Quien no es el paciente titular, el médico de la cita ni un administrador recibe 404
 * (no se revela que la cita existe).</p>
 */
@Component
@RequiredArgsConstructor
public class AppointmentAccess {

    private final AppointmentProperties properties;

    public enum Viewer {
        PATIENT,
        DOCTOR,
        ADMIN
    }

    public Viewer viewerOf(Appointment appointment, AuthenticatedUser user) {
        if (appointment.getPatient().getUser().getId().equals(user.id())) {
            return Viewer.PATIENT;
        }
        if (appointment.getDoctor().getUser().getId().equals(user.id())) {
            return Viewer.DOCTOR;
        }
        if (user.hasRole(RoleName.ROLE_ADMIN.name())) {
            return Viewer.ADMIN;
        }
        throw new ResourceNotFoundException("Cita");
    }

    /** El paciente solo cancela o reprograma hasta {@code patient-cancellation-cutoff} antes de la cita. */
    public boolean patientWithinCutoff(Appointment appointment, Instant now) {
        return Duration.between(now, appointment.getStartAt()).compareTo(properties.patientCancellationCutoff()) >= 0;
    }

    public Duration patientCutoff() {
        return properties.patientCancellationCutoff();
    }

    public boolean canCancel(Appointment a, Viewer viewer, Instant now) {
        boolean open = a.getStatus().isActive() && !a.hasStarted(now);
        return open && (viewer != Viewer.PATIENT || patientWithinCutoff(a, now));
    }

    public boolean canReschedule(Appointment a, Viewer viewer, Instant now) {
        return viewer == Viewer.PATIENT && canCancel(a, viewer, now);
    }

    public boolean canConfirm(Appointment a, Viewer viewer, Instant now) {
        return viewer == Viewer.DOCTOR && a.getStatus() == com.mediturno.appointments.entity.AppointmentStatus.PENDING
                && !a.hasStarted(now);
    }

    /** Atender o marcar inasistencia: solo el médico, una vez empezada la cita. */
    public boolean canClose(Appointment a, Viewer viewer, Instant now) {
        return viewer == Viewer.DOCTOR && a.getStatus().isActive() && a.hasStarted(now);
    }
}
