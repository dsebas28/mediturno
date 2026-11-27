package com.mediturno.authentication.dto;

/**
 * Política de contraseñas: 8 a 72 caracteres (72 bytes es el límite de BCrypt), con al menos
 * una minúscula, una mayúscula y un número. La app móvil aplica la misma regla antes de enviar.
 */
public final class PasswordPolicy {

    public static final String REGEX = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).{8,72}$";
    public static final String MESSAGE =
            "La contraseña debe tener entre 8 y 72 caracteres e incluir mayúscula, minúscula y número";

    private PasswordPolicy() {
    }

    public static boolean isValid(String password) {
        return password != null && password.matches(REGEX);
    }
}
