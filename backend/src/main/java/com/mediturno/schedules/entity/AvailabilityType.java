package com.mediturno.schedules.entity;

/** Excepción puntual sobre la agenda semanal. */
public enum AvailabilityType {
    /** Resta tiempo: vacaciones, congreso, cita personal. Sin horas = día completo. */
    BLOCKED,
    /** Añade una franja extraordinaria en una fecha concreta. */
    EXTRA
}
