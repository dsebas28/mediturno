package com.mediturno.notifications.service;

import com.mediturno.common.audit.AuditService;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.notifications.dto.NotificationDtos.BroadcastRequest;
import com.mediturno.notifications.dto.NotificationDtos.BroadcastResponse;
import com.mediturno.notifications.dto.NotificationDtos.NotificationResponse;
import com.mediturno.notifications.dto.NotificationDtos.PreferencesRequest;
import com.mediturno.notifications.dto.NotificationDtos.PreferencesResponse;
import com.mediturno.notifications.dto.NotificationDtos.RegisterDeviceRequest;
import com.mediturno.notifications.entity.DeviceToken;
import com.mediturno.notifications.entity.Notification;
import com.mediturno.notifications.entity.NotificationPreferences;
import com.mediturno.notifications.entity.NotificationType;
import com.mediturno.notifications.push.PushGateway;
import com.mediturno.notifications.repository.DeviceTokenRepository;
import com.mediturno.notifications.repository.NotificationPreferencesRepository;
import com.mediturno.notifications.repository.NotificationRepository;
import com.mediturno.security.CurrentUser;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.repository.UserRepository;
import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Centro de notificaciones, preferencias, dispositivos y avisos administrativos. */
@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notifications;
    private final NotificationPreferencesRepository preferences;
    private final DeviceTokenRepository devices;
    private final UserRepository users;
    private final PushGateway push;
    private final CurrentUser currentUser;
    private final AuditService audit;
    private final Clock clock;

    // ------------------------------------------------------------------ centro de notificaciones

    @Transactional(readOnly = true)
    public PageResponse<NotificationResponse> mine(Pageable pageable) {
        return PageResponse.from(notifications.findVisible(userId(), clock.instant(), pageable), this::toResponse);
    }

    @Transactional(readOnly = true)
    public long unreadCount() {
        return notifications.countUnread(userId(), clock.instant());
    }

    @Transactional
    public NotificationResponse markRead(Long id) {
        Notification n = notifications.findByIdAndUserId(id, userId())
                .orElseThrow(() -> new ResourceNotFoundException("Notificación"));
        n.markRead(clock.instant());
        return toResponse(n);
    }

    @Transactional
    public int markAllRead() {
        return notifications.markAllRead(userId(), clock.instant());
    }

    // ------------------------------------------------------------------ preferencias

    @Transactional(readOnly = true)
    public PreferencesResponse myPreferences() {
        Long userId = userId();
        return toResponse(preferences.findById(userId).orElseGet(() -> NotificationPreferences.defaults(userId, clock.instant())));
    }

    @Transactional
    public PreferencesResponse updatePreferences(PreferencesRequest request) {
        Long userId = userId();
        Instant now = clock.instant();
        NotificationPreferences prefs = preferences.findById(userId)
                .orElseGet(() -> preferences.save(NotificationPreferences.defaults(userId, now)));
        prefs.update(request.appointmentReminders(), request.appointmentUpdates(), request.adminMessages(),
                request.pushEnabled(), now);
        return toResponse(prefs);
    }

    // ------------------------------------------------------------------ dispositivos

    /** Registra (o reasigna) el token FCM del dispositivo al usuario autenticado. Idempotente. */
    @Transactional
    public void registerDevice(RegisterDeviceRequest request) {
        Long userId = userId();
        Instant now = clock.instant();
        devices.findByFcmToken(request.token()).ifPresentOrElse(
                d -> d.reassign(userId, request.platform(), now),
                () -> devices.save(DeviceToken.register(userId, request.token(), request.platform(), now)));
    }

    /** Al cerrar sesión: el dispositivo deja de recibir push de este usuario. */
    @Transactional
    public void unregisterDevice(String token) {
        devices.deleteForUser(token, userId());
    }

    // ------------------------------------------------------------------ avisos administrativos

    @Transactional
    public BroadcastResponse broadcast(BroadcastRequest request) {
        List<RoleName> roles = switch (request.audience()) {
            case ALL -> List.of(RoleName.ROLE_PATIENT, RoleName.ROLE_DOCTOR);
            case PATIENTS -> List.of(RoleName.ROLE_PATIENT);
            case DOCTORS -> List.of(RoleName.ROLE_DOCTOR);
        };
        Instant now = clock.instant();
        List<Notification> batch = users.findActiveIdsByRoles(roles).stream()
                .map(id -> Notification.schedule(id, null, NotificationType.ADMIN_MESSAGE, request.title().trim(),
                        request.body().trim(), now, now))
                .toList();
        notifications.saveAll(batch);
        audit.record("ADMIN_BROADCAST", "Notification", null,
                Map.of("audience", request.audience().name(), "recipients", batch.size()));
        return new BroadcastResponse(batch.size());
    }

    // ------------------------------------------------------------------ mapeo

    private Long userId() {
        return currentUser.require().id();
    }

    private NotificationResponse toResponse(Notification n) {
        return new NotificationResponse(n.getId(), n.getType(), n.getTitle(), n.getBody(), n.getAppointmentId(),
                n.getScheduledAt(), n.getReadAt() != null);
    }

    private PreferencesResponse toResponse(NotificationPreferences p) {
        return new PreferencesResponse(p.isAppointmentReminders(), p.isAppointmentUpdates(), p.isAdminMessages(),
                p.isPushEnabled(), push.isEnabled());
    }
}
