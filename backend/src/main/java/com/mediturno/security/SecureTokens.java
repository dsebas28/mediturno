package com.mediturno.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;

/** Generación y hash de secretos aleatorios (refresh tokens y códigos de recuperación). */
public final class SecureTokens {

    private static final SecureRandom RANDOM = new SecureRandom();

    /** Base32 de Crockford: sin I, L, O ni U para evitar confusiones al copiar el código a mano. */
    private static final char[] CODE_ALPHABET = "0123456789ABCDEFGHJKMNPQRSTVWXYZ".toCharArray();
    private static final int CODE_LENGTH = 10; // 50 bits de entropía

    private SecureTokens() {
    }

    /** Token opaco de 256 bits, codificado en Base64 URL-safe sin relleno. */
    public static String opaqueToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    /** Código legible para escribir en la app, con formato {@code XXXXX-XXXXX}. */
    public static String resetCode() {
        StringBuilder code = new StringBuilder(CODE_LENGTH + 1);
        for (int i = 0; i < CODE_LENGTH; i++) {
            if (i == CODE_LENGTH / 2) {
                code.append('-');
            }
            code.append(CODE_ALPHABET[RANDOM.nextInt(CODE_ALPHABET.length)]);
        }
        return code.toString();
    }

    /** Normaliza un código escrito por el usuario: mayúsculas, sin guiones ni espacios. */
    public static String normalizeCode(String code) {
        return code == null ? "" : code.replaceAll("[\\s-]", "").toUpperCase();
    }

    /** SHA-256 en hexadecimal (64 caracteres): lo único que se guarda en la base de datos. */
    public static String sha256(String value) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 no disponible en la JVM", e);
        }
    }
}
