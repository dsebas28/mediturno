package com.mediturno.notifications.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Ejecuta periódicamente el envío de notificaciones vencidas (incluidos los recordatorios). */
@Slf4j
@Component
@RequiredArgsConstructor
class NotificationDispatcher {

    private final NotificationDispatchService dispatchService;

    @Scheduled(fixedDelayString = "${app.notifications.dispatch-interval}", initialDelayString = "PT10S")
    void run() {
        try {
            int processed = dispatchService.dispatchDue();
            if (processed > 0) {
                log.debug("Notificaciones procesadas: {}", processed);
            }
        } catch (RuntimeException e) {
            log.error("Fallo en el ciclo de envío de notificaciones", e);
        }
    }
}
