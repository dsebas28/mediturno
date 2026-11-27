package com.mediturno.notifications.service;

import com.mediturno.appointments.repository.AppointmentRepository;
import com.mediturno.config.NotificationProperties;
import com.mediturno.notifications.entity.DeviceToken;
import com.mediturno.notifications.entity.Notification;
import com.mediturno.notifications.entity.NotificationPreferences;
import com.mediturno.notifications.entity.NotificationType;
import com.mediturno.notifications.push.PushGateway;
import com.mediturno.notifications.push.PushGateway.PushException;
import com.mediturno.notifications.push.PushGateway.PushResult;
import com.mediturno.notifications.repository.DeviceTokenRepository;
import com.mediturno.notifications.repository.NotificationPreferencesRepository;
import com.mediturno.notifications.repository.NotificationRepository;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Entrega las notificaciones vencidas: verifica que sigan aplicando, respeta las preferencias del
 * usuario, envía el push (si hay Firebase y dispositivos) y las marca como entregadas.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationDispatchService {

    private final NotificationRepository notifications;
    private final NotificationPreferencesRepository preferences;
    private final DeviceTokenRepository devices;
    private final AppointmentRepository appointments;
    private final PushGateway push;
    private final NotificationProperties properties;
    private final Clock clock;

    /** @return cuántas notificaciones se procesaron en este ciclo */
    @Transactional
    public int dispatchDue() {
        Instant now = clock.instant();
        List<Notification> due = notifications.lockDue(now, properties.batchSize());
        for (Notification n : due) {
            dispatch(n, now);
        }
        return due.size();
    }

    private void dispatch(Notification n, Instant now) {
        if (n.getType() == NotificationType.APPOINTMENT_REMINDER && !appointmentStillUpcoming(n, now)) {
            n.skip();
            return;
        }
        NotificationPreferences prefs = preferences.findById(n.getUserId())
                .orElseGet(() -> NotificationPreferences.defaults(n.getUserId(), now));
        if (!prefs.allows(n.getType().category())) {
            n.skip();
            return;
        }
        if (prefs.isPushEnabled() && push.isEnabled()) {
            List<String> tokens = devices.findByUserId(n.getUserId()).stream().map(DeviceToken::getFcmToken).toList();
            if (!tokens.isEmpty()) {
                try {
                    PushResult result = push.send(tokens, n.getTitle(), n.getBody(), data(n));
                    if (!result.invalidTokens().isEmpty()) {
                        devices.deleteByTokens(result.invalidTokens());
                    }
                } catch (PushException e) {
                    // Reintento con espera creciente: 1, 2, 4… minutos.
                    Duration backoff = Duration.ofMinutes(1L << n.getAttempts());
                    n.registerFailure(e.getMessage(), properties.maxAttempts(), now.plus(backoff));
                    log.warn("Fallo de push (notificación {}, intento {})", n.getId(), n.getAttempts());
                    return;
                }
            }
        }
        n.markSent(now);
    }

    private boolean appointmentStillUpcoming(Notification n, Instant now) {
        return n.getAppointmentId() != null && appointments.findById(n.getAppointmentId())
                .filter(a -> a.getStatus().isActive() && a.getStartAt().isAfter(now))
                .isPresent();
    }

    /** Datos para que la app abra la pantalla correcta al tocar el push (sin datos personales). */
    private static Map<String, String> data(Notification n) {
        return n.getAppointmentId() == null
                ? Map.of("type", n.getType().name(), "notificationId", String.valueOf(n.getId()))
                : Map.of("type", n.getType().name(), "notificationId", String.valueOf(n.getId()),
                        "appointmentId", String.valueOf(n.getAppointmentId()));
    }
}
