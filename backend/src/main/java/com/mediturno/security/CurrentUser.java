package com.mediturno.security;

import com.mediturno.exceptions.ApiException;
import com.mediturno.exceptions.ErrorCode;
import java.util.Optional;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

/**
 * Acceso al usuario autenticado de la petición actual. Centraliza la lectura del
 * {@code SecurityContext} para que los servicios no dependan de detalles de Spring Security.
 */
@Component
public class CurrentUser {

    public Optional<AuthenticatedUser> get() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getPrincipal() instanceof AuthenticatedUser user) {
            return Optional.of(user);
        }
        return Optional.empty();
    }

    public Optional<Long> id() {
        return get().map(AuthenticatedUser::id);
    }

    /** Usuario autenticado o 401 si no lo hay. */
    public AuthenticatedUser require() {
        return get().orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
    }
}
