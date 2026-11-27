package com.mediturno.notifications.service;

import com.mediturno.appointments.service.AppointmentEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

/**
 * Escucha los eventos de citas DESPUÉS de confirmar la transacción: si la reserva se revierte,
 * no se notifica nada. Un fallo al crear notificaciones nunca afecta la operación de la cita.
 */
@Slf4j
@Component
@RequiredArgsConstructor
class AppointmentNotificationListener {

    private final AppointmentNotifier notifier;

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    void onAppointmentEvent(AppointmentEvent event) {
        try {
            notifier.handle(event);
        } catch (RuntimeException e) {
            log.error("No se pudieron crear las notificaciones de la cita {} ({})",
                    event.appointmentId(), event.type(), e);
        }
    }
}
