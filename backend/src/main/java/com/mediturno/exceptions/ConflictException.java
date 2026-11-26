package com.mediturno.exceptions;

/** 409: el estado actual de los datos impide la operación (duplicado, horario ocupado, etc.). */
public class ConflictException extends ApiException {

    public ConflictException(ErrorCode errorCode) {
        super(errorCode);
    }

    public ConflictException(ErrorCode errorCode, String message) {
        super(errorCode, message);
    }
}
