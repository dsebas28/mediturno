package com.mediturno.notifications.entity;

public enum NotificationStatus {
    /** Pendiente de envío (programada para {@code scheduledAt}). */
    SCHEDULED,
    /** Entregada (en el centro de notificaciones y, si aplica, por push). */
    SENT,
    /** El push falló tras agotar reintentos (sigue visible en la app). */
    FAILED,
    /** Descartada: la cita ya no aplica o el usuario desactivó esa categoría. */
    SKIPPED
}
