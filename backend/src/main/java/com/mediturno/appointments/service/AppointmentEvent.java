package com.mediturno.appointments.service;

/**
 * Evento de dominio publicado tras cada cambio relevante de una cita.
 * El módulo de notificaciones (Fase 9) lo escucha después de confirmar la transacción.
 */
public record AppointmentEvent(Type type, Long appointmentId, Long actorUserId) {

    public enum Type {
        CREATED,
        CONFIRMED,
        CANCELLED,
        RESCHEDULED,
        COMPLETED,
        NO_SHOW
    }
}
