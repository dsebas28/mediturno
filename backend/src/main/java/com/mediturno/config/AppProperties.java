package com.mediturno.config;

import jakarta.validation.constraints.NotBlank;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Propiedades propias de la aplicación (prefijo {@code app}).
 *
 * @param timezone       zona horaria de negocio usada para calcular agendas (p. ej. America/Bogota)
 * @param cors           configuración CORS para clientes web (la app móvil nativa no la necesita)
 * @param mail           remitente de los correos de la plataforma
 * @param bootstrapAdmin credenciales opcionales para crear el primer administrador
 */
@Validated
@ConfigurationProperties(prefix = "app")
public record AppProperties(@NotBlank String timezone, Cors cors, Mail mail, BootstrapAdmin bootstrapAdmin) {

    public AppProperties {
        cors = cors == null ? new Cors(List.of()) : cors;
        mail = mail == null ? new Mail("MediTurno <no-reply@mediturno.dev>") : mail;
        bootstrapAdmin = bootstrapAdmin == null ? new BootstrapAdmin(null, null) : bootstrapAdmin;
    }

    /**
     * @param allowedOrigins orígenes permitidos explícitamente; vacío = ningún origen web.
     */
    public record Cors(List<String> allowedOrigins) {
        public Cors {
            allowedOrigins = allowedOrigins == null ? List.of() : List.copyOf(allowedOrigins);
        }
    }

    public record Mail(String from) {
    }

    public record BootstrapAdmin(String email, String password) {
        public boolean isConfigured() {
            return email != null && !email.isBlank() && password != null && !password.isBlank();
        }
    }
}
