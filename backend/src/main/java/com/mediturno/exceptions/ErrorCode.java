package com.mediturno.exceptions;

import org.springframework.http.HttpStatus;

/**
 * Catálogo de errores de la API. El {@code code} es el contrato estable que consume la app
 * (no depende del texto); {@code defaultMessage} es un mensaje en español apto para el usuario.
 */
public enum ErrorCode {

    // 400
    VALIDATION_ERROR(HttpStatus.BAD_REQUEST, "Los datos enviados no son válidos."),
    MALFORMED_REQUEST(HttpStatus.BAD_REQUEST, "La solicitud tiene un formato inválido."),
    INVALID_RESET_CODE(HttpStatus.BAD_REQUEST, "El código no es válido o ya expiró. Solicita uno nuevo."),
    // 401 / 403
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "Debes iniciar sesión para continuar."),
    INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "Correo o contraseña incorrectos."),
    INVALID_TOKEN(HttpStatus.UNAUTHORIZED, "La sesión no es válida o expiró."),
    ACCESS_DENIED(HttpStatus.FORBIDDEN, "No tienes permiso para realizar esta acción."),
    ACCOUNT_LOCKED(HttpStatus.FORBIDDEN, "La cuenta está bloqueada temporalmente."),
    // 404
    RESOURCE_NOT_FOUND(HttpStatus.NOT_FOUND, "El recurso solicitado no existe."),
    // 409
    DUPLICATE_RESOURCE(HttpStatus.CONFLICT, "Ya existe un registro con esos datos."),
    SLOT_UNAVAILABLE(HttpStatus.CONFLICT, "El horario seleccionado ya no está disponible."),
    CONCURRENT_MODIFICATION(HttpStatus.CONFLICT, "El registro fue modificado por otra persona. Intenta de nuevo."),
    // 422
    BUSINESS_RULE_VIOLATION(HttpStatus.UNPROCESSABLE_ENTITY, "La operación no cumple las reglas del negocio."),
    INVALID_STATE_TRANSITION(HttpStatus.UNPROCESSABLE_ENTITY, "La operación no está permitida en el estado actual."),
    // 429
    TOO_MANY_REQUESTS(HttpStatus.TOO_MANY_REQUESTS, "Demasiados intentos. Espera un momento e intenta de nuevo."),
    // 500
    INTERNAL_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "Ocurrió un error inesperado. Intenta más tarde.");

    private final HttpStatus status;
    private final String defaultMessage;

    ErrorCode(HttpStatus status, String defaultMessage) {
        this.status = status;
        this.defaultMessage = defaultMessage;
    }

    public HttpStatus status() {
        return status;
    }

    public String defaultMessage() {
        return defaultMessage;
    }
}
