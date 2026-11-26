package com.mediturno.security;

import java.util.Set;

/**
 * Principal de seguridad de MediTurno: identidad mínima extraída del access token.
 * No contiene datos personales más allá del email (necesario para trazabilidad).
 *
 * @param id    id de {@code users}
 * @param email correo del usuario
 * @param roles nombres de rol, p. ej. {@code ROLE_PATIENT}
 */
public record AuthenticatedUser(Long id, String email, Set<String> roles) {

    public AuthenticatedUser {
        roles = roles == null ? Set.of() : Set.copyOf(roles);
    }

    public boolean hasRole(String role) {
        return roles.contains(role);
    }
}
