package com.mediturno.common.mail;

import com.mediturno.config.AppProperties;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.mail.MailException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

/**
 * Envío de correos transaccionales. En desarrollo el SMTP es Mailpit (http://localhost:8025).
 * Los fallos se registran sin datos personales y no interrumpen la operación que los originó.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MailService {

    private final JavaMailSender mailSender;
    private final AppProperties properties;

    @Async
    public void sendPasswordResetCode(String to, String code, Duration validity) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(properties.mail().from());
        message.setTo(to);
        message.setSubject("MediTurno · Código para restablecer tu contraseña");
        message.setText("""
                Hola,

                Recibimos una solicitud para restablecer la contraseña de tu cuenta en MediTurno.

                Tu código es: %s

                Escríbelo en la aplicación. Vence en %d minutos y solo puede usarse una vez.

                Si no fuiste tú, ignora este correo: tu contraseña no cambiará.

                — Equipo MediTurno
                """.formatted(code, validity.toMinutes()));
        try {
            mailSender.send(message);
        } catch (MailException e) {
            log.error("No se pudo enviar el correo de recuperación de contraseña: {}", e.getClass().getSimpleName());
        }
    }
}
