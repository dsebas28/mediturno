package com.mediturno.notifications.push;

import com.google.firebase.FirebaseApp;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.ApnsConfig;
import com.google.firebase.messaging.Aps;
import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import com.google.firebase.messaging.SendResponse;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import lombok.extern.slf4j.Slf4j;

/** Push real mediante Firebase Cloud Messaging (Android e iOS). */
@Slf4j
public class FcmPushGateway implements PushGateway {

    /** Límite de FCM por envío multicast. */
    private static final int MAX_TOKENS = 500;

    private final FirebaseMessaging messaging;

    public FcmPushGateway(FirebaseApp app) {
        this.messaging = FirebaseMessaging.getInstance(app);
    }

    @Override
    public PushResult send(Collection<String> tokens, String title, String body, Map<String, String> data) {
        if (tokens.isEmpty()) {
            return PushResult.none();
        }
        List<String> targets = tokens.stream().limit(MAX_TOKENS).toList();
        MulticastMessage message = MulticastMessage.builder()
                .addAllTokens(targets)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                .putAllData(data)
                .setAndroidConfig(AndroidConfig.builder().setPriority(AndroidConfig.Priority.HIGH).build())
                .setApnsConfig(ApnsConfig.builder().setAps(Aps.builder().setSound("default").build()).build())
                .build();
        try {
            BatchResponse response = messaging.sendEachForMulticast(message);
            Set<String> invalid = new HashSet<>();
            List<SendResponse> responses = response.getResponses();
            for (int i = 0; i < responses.size(); i++) {
                FirebaseMessagingException error = responses.get(i).getException();
                if (error != null && isPermanent(error.getMessagingErrorCode())) {
                    invalid.add(targets.get(i));
                }
            }
            if (response.getSuccessCount() == 0 && invalid.size() < targets.size()) {
                // Ningún envío exitoso y no por tokens inválidos: problema transitorio → reintentar.
                throw new PushException("FCM no entregó el mensaje a ningún dispositivo", null);
            }
            return new PushResult(response.getSuccessCount(), invalid);
        } catch (FirebaseMessagingException e) {
            throw new PushException("Error de FCM: " + e.getMessagingErrorCode(), e);
        }
    }

    @Override
    public boolean isEnabled() {
        return true;
    }

    private static boolean isPermanent(MessagingErrorCode code) {
        return code == MessagingErrorCode.UNREGISTERED || code == MessagingErrorCode.INVALID_ARGUMENT
                || code == MessagingErrorCode.SENDER_ID_MISMATCH;
    }
}
