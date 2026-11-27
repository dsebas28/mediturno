package com.mediturno.notifications.dto;

import com.mediturno.notifications.entity.DevicePlatform;
import com.mediturno.notifications.entity.NotificationType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;

/** DTOs del módulo de notificaciones. */
public final class NotificationDtos {

    private NotificationDtos() {
    }

    public record NotificationResponse(
            Long id,
            NotificationType type,
            String title,
            String body,
            Long appointmentId,
            Instant createdAt,
            boolean read) {
    }

    public record UnreadCountResponse(long unread) {
    }

    public record PreferencesResponse(
            boolean appointmentReminders,
            boolean appointmentUpdates,
            boolean adminMessages,
            boolean pushEnabled,
            boolean pushAvailable) {
    }

    public record PreferencesRequest(
            @NotNull Boolean appointmentReminders,
            @NotNull Boolean appointmentUpdates,
            @NotNull Boolean adminMessages,
            @NotNull Boolean pushEnabled) {
    }

    public record RegisterDeviceRequest(
            @NotBlank(message = "El token es obligatorio")
            @Size(max = 512, message = "Token inválido")
            String token,
            @NotNull(message = "La plataforma es obligatoria")
            DevicePlatform platform) {

        @Override
        public String toString() {
            return "RegisterDeviceRequest[platform=" + platform + ", token=***]";
        }
    }

    public enum Audience { ALL, PATIENTS, DOCTORS }

    public record BroadcastRequest(
            @NotBlank(message = "El título es obligatorio")
            @Size(max = 150, message = "El título admite máximo 150 caracteres")
            String title,
            @NotBlank(message = "El mensaje es obligatorio")
            @Size(max = 1000, message = "El mensaje admite máximo 1000 caracteres")
            String body,
            @NotNull(message = "El público es obligatorio")
            Audience audience) {
    }

    public record BroadcastResponse(int recipients) {
    }
}
