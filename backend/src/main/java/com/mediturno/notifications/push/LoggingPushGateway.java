package com.mediturno.notifications.push;

import java.util.Collection;
import java.util.Map;
import lombok.extern.slf4j.Slf4j;

/**
 * Implementación sin Firebase: no envía push, solo deja constancia en el log (sin datos personales).
 * Las notificaciones siguen llegando al centro de notificaciones de la app.
 */
@Slf4j
public class LoggingPushGateway implements PushGateway {

    @Override
    public PushResult send(Collection<String> tokens, String title, String body, Map<String, String> data) {
        log.debug("Push omitido (Firebase no configurado): tipo={}, dispositivos={}", data.get("type"), tokens.size());
        return PushResult.none();
    }

    @Override
    public boolean isEnabled() {
        return false;
    }
}
