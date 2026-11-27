package com.mediturno.notifications.repository;

import com.mediturno.notifications.entity.Notification;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    /** Centro de notificaciones: lo ya vencido (los recordatorios futuros aún no se muestran). */
    @Query(value = """
            select n from Notification n
            where n.userId = :userId and n.status <> com.mediturno.notifications.entity.NotificationStatus.SKIPPED
              and n.scheduledAt <= :now
            order by n.scheduledAt desc, n.id desc""",
            countQuery = """
            select count(n) from Notification n
            where n.userId = :userId and n.status <> com.mediturno.notifications.entity.NotificationStatus.SKIPPED
              and n.scheduledAt <= :now""")
    Page<Notification> findVisible(@Param("userId") Long userId, @Param("now") Instant now, Pageable pageable);

    @Query("""
            select count(n) from Notification n
            where n.userId = :userId and n.readAt is null
              and n.status <> com.mediturno.notifications.entity.NotificationStatus.SKIPPED
              and n.scheduledAt <= :now""")
    long countUnread(@Param("userId") Long userId, @Param("now") Instant now);

    Optional<Notification> findByIdAndUserId(Long id, Long userId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            update Notification n set n.readAt = :now
            where n.userId = :userId and n.readAt is null and n.scheduledAt <= :now""")
    int markAllRead(@Param("userId") Long userId, @Param("now") Instant now);

    /**
     * Cola de envío. {@code FOR UPDATE SKIP LOCKED}: con varias instancias del backend, cada una toma
     * filas distintas y ninguna notificación se envía dos veces.
     */
    @Query(value = """
            SELECT * FROM notifications
            WHERE status = 'SCHEDULED' AND scheduled_at <= :now
            ORDER BY scheduled_at
            LIMIT :limit
            FOR UPDATE SKIP LOCKED""", nativeQuery = true)
    List<Notification> lockDue(@Param("now") Instant now, @Param("limit") int limit);

    /** Descarta recordatorios pendientes de una cita (cancelada o reprogramada). */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("""
            update Notification n set n.status = com.mediturno.notifications.entity.NotificationStatus.SKIPPED
            where n.appointmentId = :appointmentId
              and n.type = com.mediturno.notifications.entity.NotificationType.APPOINTMENT_REMINDER
              and n.status = com.mediturno.notifications.entity.NotificationStatus.SCHEDULED""")
    int skipPendingReminders(@Param("appointmentId") Long appointmentId);
}
