package com.mediturno.appointments.entity;

import java.util.EnumSet;
import java.util.Set;

/**
 * Estados de una cita.
 *
 * <pre>
 *   PENDING ──confirmar──► CONFIRMED ──atender──► COMPLETED
 *      │                       │  └──no asistió──► NO_SHOW
 *      └──────cancelar─────────┴──► CANCELLED
 * </pre>
 */
public enum AppointmentStatus {
    PENDING,
    CONFIRMED,
    CANCELLED,
    COMPLETED,
    NO_SHOW;

    /** Estados que ocupan el horario (coinciden con el WHERE de las restricciones EXCLUDE). */
    public static final Set<AppointmentStatus> ACTIVE = EnumSet.of(PENDING, CONFIRMED);

    public boolean isActive() {
        return ACTIVE.contains(this);
    }
}
