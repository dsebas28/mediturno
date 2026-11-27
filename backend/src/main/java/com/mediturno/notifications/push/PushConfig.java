package com.mediturno.notifications.push;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Elige la implementación de push: Firebase si existe {@code app.firebase.credentials-file},
 * o el registro en log si no. El JSON de la cuenta de servicio NUNCA se versiona.
 */
@Slf4j
@Configuration
public class PushConfig {

    @Bean
    PushGateway pushGateway(@Value("${app.firebase.credentials-file:}") String credentialsFile) throws IOException {
        if (credentialsFile == null || credentialsFile.isBlank()) {
            log.info("Push desactivado: FIREBASE_CREDENTIALS_FILE no está definido (solo centro de notificaciones)");
            return new LoggingPushGateway();
        }
        try (InputStream credentials = new FileInputStream(credentialsFile)) {
            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(credentials))
                    .build();
            FirebaseApp app = FirebaseApp.getApps().stream()
                    .filter(a -> a.getName().equals("mediturno"))
                    .findFirst()
                    .orElseGet(() -> FirebaseApp.initializeApp(options, "mediturno"));
            log.info("Push activado con Firebase Cloud Messaging");
            return new FcmPushGateway(app);
        }
    }
}
