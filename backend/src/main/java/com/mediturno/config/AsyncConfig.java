package com.mediturno.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableAsync;

/**
 * Habilita {@code @Async}. Se usa para enviar correos sin bloquear la respuesta HTTP: además,
 * evita que el tiempo de respuesta de "olvidé mi contraseña" revele si el correo existe.
 */
@Configuration
@EnableAsync
public class AsyncConfig {
}
