package com.mediturno.config;

import jakarta.validation.constraints.NotBlank;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Propiedades propias de la aplicación (prefijo {@code app}).
 *
 * @param timezone zona horaria de negocio usada para calcular agendas (p. ej. America/Bogota)
 * @param cors     configuración CORS para clientes web (la app móvil nativa no la necesita)
 */
@Validated
@ConfigurationProperties(prefix = "app")
public record AppProperties(@NotBlank String timezone, Cors cors) {

    public AppProperties {
        if (cors == null) {
            cors = new Cors(List.of());
        }
    }

    /**
     * @param allowedOrigins orígenes permitidos explícitamente; vacío = ningún origen web.
     */
    public record Cors(List<String> allowedOrigins) {
        public Cors {
            allowedOrigins = allowedOrigins == null ? List.of() : List.copyOf(allowedOrigins);
        }
    }
}
