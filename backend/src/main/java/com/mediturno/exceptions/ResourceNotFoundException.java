package com.mediturno.exceptions;

/** 404: el recurso no existe o el usuario no puede saber que existe. */
public class ResourceNotFoundException extends ApiException {

    public ResourceNotFoundException(String resourceName) {
        super(ErrorCode.RESOURCE_NOT_FOUND, resourceName + " no encontrado.");
    }
}
