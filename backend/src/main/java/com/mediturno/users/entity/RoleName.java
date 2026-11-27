package com.mediturno.users.entity;

/** Roles del sistema; coinciden con {@code roles.name} y con los claims del JWT. */
public enum RoleName {
    ROLE_PATIENT,
    ROLE_DOCTOR,
    ROLE_ADMIN
}
