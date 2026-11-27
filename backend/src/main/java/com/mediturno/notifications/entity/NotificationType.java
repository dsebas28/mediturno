package com.mediturno.notifications.entity;

/** Tipos de notificación (coinciden con el CHECK de la tabla). */
public enum NotificationType {
    APPOINTMENT_CREATED(Category.UPDATES),
    APPOINTMENT_CONFIRMED(Category.UPDATES),
    APPOINTMENT_CANCELLED(Category.UPDATES),
    APPOINTMENT_RESCHEDULED(Category.UPDATES),
    APPOINTMENT_REMINDER(Category.REMINDERS),
    ADMIN_MESSAGE(Category.ADMIN);

    /** Categoría que el usuario puede activar o desactivar en sus preferencias. */
    public enum Category { UPDATES, REMINDERS, ADMIN }

    private final Category category;

    NotificationType(Category category) {
        this.category = category;
    }

    public Category category() {
        return category;
    }
}
