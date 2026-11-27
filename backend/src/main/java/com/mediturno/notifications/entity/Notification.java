package com.mediturno.notifications.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * Notificación para un usuario. Las inmediatas se programan para "ahora" y los recordatorios
 * para su momento; un despachador periódico las entrega (push + centro de notificaciones).
 */
@Entity
@Table(name = "notifications")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false, updatable = false)
    private Long userId;

    @Column(name = "appointment_id", updatable = false)
    private Long appointmentId;

    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 40, updatable = false)
    private NotificationType type;

    @Column(name = "title", nullable = false, length = 150)
    private String title;

    @Column(name = "body", nullable = false, length = 1000)
    private String body;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 15)
    private NotificationStatus status;

    @Column(name = "scheduled_at", nullable = false)
    private Instant scheduledAt;

    @Column(name = "sent_at")
    private Instant sentAt;

    @Column(name = "read_at")
    private Instant readAt;

    @Column(name = "attempts", nullable = false)
    private short attempts;

    @Column(name = "last_error", length = 500)
    private String lastError;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    public static Notification schedule(Long userId, Long appointmentId, NotificationType type, String title,
                                        String body, Instant scheduledAt, Instant now) {
        Notification n = new Notification();
        n.userId = userId;
        n.appointmentId = appointmentId;
        n.type = type;
        n.title = title;
        n.body = body;
        n.status = NotificationStatus.SCHEDULED;
        n.scheduledAt = scheduledAt;
        n.createdAt = now;
        return n;
    }

    public void markSent(Instant now) {
        status = NotificationStatus.SENT;
        sentAt = now;
        lastError = null;
    }

    public void skip() {
        status = NotificationStatus.SKIPPED;
    }

    /** Registra un fallo de push: reintenta más tarde o, si se agotaron los intentos, FAILED. */
    public void registerFailure(String error, int maxAttempts, Instant retryAt) {
        attempts++;
        lastError = error == null ? null : error.substring(0, Math.min(500, error.length()));
        if (attempts >= maxAttempts) {
            status = NotificationStatus.FAILED;
        } else {
            scheduledAt = retryAt;
        }
    }

    public void markRead(Instant now) {
        if (readAt == null) {
            readAt = now;
        }
    }
}
