package com.mediturno.notifications.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** Preferencias del usuario. Si no existe la fila, todo está activado. */
@Entity
@Table(name = "notification_preferences")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class NotificationPreferences {

    @Id
    @Column(name = "user_id")
    private Long userId;

    @Column(name = "appointment_reminders", nullable = false)
    private boolean appointmentReminders = true;

    @Column(name = "appointment_updates", nullable = false)
    private boolean appointmentUpdates = true;

    @Column(name = "admin_messages", nullable = false)
    private boolean adminMessages = true;

    @Column(name = "push_enabled", nullable = false)
    private boolean pushEnabled = true;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    public static NotificationPreferences defaults(Long userId, Instant now) {
        NotificationPreferences p = new NotificationPreferences();
        p.userId = userId;
        p.updatedAt = now;
        return p;
    }

    public void update(boolean reminders, boolean updates, boolean admin, boolean push, Instant now) {
        this.appointmentReminders = reminders;
        this.appointmentUpdates = updates;
        this.adminMessages = admin;
        this.pushEnabled = push;
        this.updatedAt = now;
    }

    public boolean allows(NotificationType.Category category) {
        return switch (category) {
            case UPDATES -> appointmentUpdates;
            case REMINDERS -> appointmentReminders;
            case ADMIN -> adminMessages;
        };
    }
}
