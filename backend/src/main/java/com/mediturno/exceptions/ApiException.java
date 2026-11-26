package com.mediturno.exceptions;

/**
 * Excepción de dominio que se traduce a una respuesta RFC 7807 con el {@link ErrorCode} indicado.
 * El mensaje debe ser apto para mostrarse al usuario: nunca incluir datos sensibles ni detalles internos.
 */
public class ApiException extends RuntimeException {

    private final ErrorCode errorCode;

    public ApiException(ErrorCode errorCode) {
        this(errorCode, errorCode.defaultMessage());
    }

    public ApiException(ErrorCode errorCode, String message) {
        super(message);
        this.errorCode = errorCode;
    }

    public ErrorCode getErrorCode() {
        return errorCode;
    }
}
