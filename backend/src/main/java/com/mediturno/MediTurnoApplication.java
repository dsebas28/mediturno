package com.mediturno;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

/**
 * Punto de entrada de la API de MediTurno.
 *
 * <p>Se excluye {@link UserDetailsServiceAutoConfiguration} para que Spring Boot no genere
 * un usuario en memoria con contraseña aleatoria; la autenticación real (JWT contra la base
 * de datos) se implementa en el módulo {@code authentication}.</p>
 */
@SpringBootApplication(exclude = UserDetailsServiceAutoConfiguration.class)
@ConfigurationPropertiesScan
public class MediTurnoApplication {

    public static void main(String[] args) {
        SpringApplication.run(MediTurnoApplication.class, args);
    }
}
