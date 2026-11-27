package com.mediturno.authentication.dto;

import java.time.Instant;
import java.util.List;

/** Identidad del usuario autenticado. */
public record MeResponse(
        Long id,
        String email,
        List<String> roles,
        String consentVersion,
        Instant consentAcceptedAt) {
}
