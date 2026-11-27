package com.mediturno.appointments.entity;

import com.mediturno.common.entity.BaseEntity;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.patients.entity.Patient;
import com.mediturno.specialties.entity.Specialty;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * Cita médica. Las transiciones de estado solo ocurren mediante los métodos de esta clase,
 * que validan que el cambio sea legal (máquina de estados en el dominio, no en el controlador).
 */
@Entity
@Table(name = "appointments")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Appointment extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "patient_id", nullable = false, updatable = false)
    private Patient patient;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "doctor_id", nullable = false, updatable = false)
    private Doctor doctor;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "specialty_id", nullable = false, updatable = false)
    private Specialty specialty;

    @Column(name = "start_at", nullable = false, updatable = false)
    private Instant startAt;

    @Column(name = "end_at", nullable = false, updatable = false)
    private Instant endAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 15)
    private AppointmentStatus status;

    @Column(name = "reason", length = 500)
    private String reason;

    @Column(name = "cancellation_reason", length = 500)
    private String cancellationReason;

    @Column(name = "cancelled_by_user_id")
    private Long cancelledByUserId;

    @Column(name = "cancelled_at")
    private Instant cancelledAt;

    @Column(name = "confirmed_at")
    private Instant confirmedAt;

    @Column(name = "completed_at")
    private Instant completedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rescheduled_from_id", updatable = false)
    private Appointment rescheduledFrom;

    public static Appointment book(Patient patient, Doctor doctor, Specialty specialty, Instant startAt,
                                   Instant endAt, String reason, Appointment rescheduledFrom) {
        Appointment appointment = new Appointment();
        appointment.patient = patient;
        appointment.doctor = doctor;
        appointment.specialty = specialty;
        appointment.startAt = startAt;
        appointment.endAt = endAt;
        appointment.status = AppointmentStatus.PENDING;
        appointment.reason = reason == null || reason.isBlank() ? null : reason.trim();
        appointment.rescheduledFrom = rescheduledFrom;
        return appointment;
    }

    // ------------------------------------------------------------------ transiciones

    public void confirm(Instant now) {
        requireStatus(AppointmentStatus.PENDING, "Solo se pueden confirmar citas pendientes.");
        requireNotStarted(now, "No se puede confirmar una cita que ya empezó.");
        status = AppointmentStatus.CONFIRMED;
        confirmedAt = now;
    }

    public void cancel(Long byUserId, String reason, Instant now) {
        if (!status.isActive()) {
            throw invalid("Solo se pueden cancelar citas pendientes o confirmadas.");
        }
        requireNotStarted(now, "No se puede cancelar una cita que ya empezó.");
        status = AppointmentStatus.CANCELLED;
        cancelledAt = now;
        cancelledByUserId = byUserId;
        cancellationReason = reason == null || reason.isBlank() ? null : reason.trim();
    }

    /** Registra la atención. Se permite desde PENDING por si el médico no alcanzó a confirmar. */
    public void complete(Instant now) {
        if (!status.isActive()) {
            throw invalid("Solo se pueden atender citas pendientes o confirmadas.");
        }
        requireStarted(now, "La cita aún no ha empezado.");
        status = AppointmentStatus.COMPLETED;
        completedAt = now;
    }

    public void markNoShow(Instant now) {
        if (!status.isActive()) {
            throw invalid("Solo se puede marcar inasistencia en citas pendientes o confirmadas.");
        }
        requireStarted(now, "La cita aún no ha empezado.");
        status = AppointmentStatus.NO_SHOW;
    }

    public boolean hasStarted(Instant now) {
        return !startAt.isAfter(now);
    }

    private void requireStatus(AppointmentStatus expected, String message) {
        if (status != expected) {
            throw invalid(message);
        }
    }

    private void requireNotStarted(Instant now, String message) {
        if (hasStarted(now)) {
            throw invalid(message);
        }
    }

    private void requireStarted(Instant now, String message) {
        if (!hasStarted(now)) {
            throw invalid(message);
        }
    }

    private static BusinessRuleException invalid(String message) {
        return new BusinessRuleException(ErrorCode.INVALID_STATE_TRANSITION, message);
    }
}
