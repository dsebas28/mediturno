package com.mediturno.notifications.controller;

import com.mediturno.common.dto.PageResponse;
import com.mediturno.notifications.dto.NotificationDtos.BroadcastRequest;
import com.mediturno.notifications.dto.NotificationDtos.BroadcastResponse;
import com.mediturno.notifications.dto.NotificationDtos.NotificationResponse;
import com.mediturno.notifications.dto.NotificationDtos.PreferencesRequest;
import com.mediturno.notifications.dto.NotificationDtos.PreferencesResponse;
import com.mediturno.notifications.dto.NotificationDtos.RegisterDeviceRequest;
import com.mediturno.notifications.dto.NotificationDtos.UnreadCountResponse;
import com.mediturno.notifications.service.NotificationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Notificaciones", description = "Centro de notificaciones, preferencias y dispositivos (push)")
@RestController
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService service;

    @Operation(summary = "Mis notificaciones (más recientes primero)")
    @GetMapping("/api/v1/notifications")
    public PageResponse<NotificationResponse> mine(@PageableDefault(size = 30) Pageable pageable) {
        return service.mine(PageRequest.of(pageable.getPageNumber(), Math.min(pageable.getPageSize(), 50)));
    }

    @Operation(summary = "Número de notificaciones sin leer")
    @GetMapping("/api/v1/notifications/unread-count")
    public UnreadCountResponse unread() {
        return new UnreadCountResponse(service.unreadCount());
    }

    @Operation(summary = "Marcar una notificación como leída")
    @PatchMapping("/api/v1/notifications/{id}/read")
    public NotificationResponse read(@PathVariable Long id) {
        return service.markRead(id);
    }

    @Operation(summary = "Marcar todas como leídas")
    @PatchMapping("/api/v1/notifications/read-all")
    public Map<String, Integer> readAll() {
        return Map.of("updated", service.markAllRead());
    }

    @Operation(summary = "Mis preferencias de notificación",
            description = "pushAvailable indica si el servidor tiene Firebase configurado.")
    @GetMapping("/api/v1/notifications/preferences")
    public PreferencesResponse preferences() {
        return service.myPreferences();
    }

    @Operation(summary = "Actualizar mis preferencias de notificación")
    @PutMapping("/api/v1/notifications/preferences")
    public PreferencesResponse updatePreferences(@Valid @RequestBody PreferencesRequest request) {
        return service.updatePreferences(request);
    }

    @Operation(summary = "Registrar el dispositivo para push (token FCM)")
    @PostMapping("/api/v1/notifications/devices")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void registerDevice(@Valid @RequestBody RegisterDeviceRequest request) {
        service.registerDevice(request);
    }

    @Operation(summary = "Dejar de recibir push en este dispositivo (al cerrar sesión)")
    @DeleteMapping("/api/v1/notifications/devices")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unregisterDevice(@Valid @RequestBody RegisterDeviceRequest request) {
        service.unregisterDevice(request.token());
    }

    @Operation(summary = "Enviar un aviso administrativo (ADMIN)",
            description = "Llega al centro de notificaciones (y por push) de pacientes, médicos o ambos.")
    @PostMapping("/api/v1/admin/notifications")
    @ResponseStatus(HttpStatus.CREATED)
    public BroadcastResponse broadcast(@Valid @RequestBody BroadcastRequest request) {
        return service.broadcast(request);
    }
}
