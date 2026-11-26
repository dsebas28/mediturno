package com.mediturno.exceptions;

import java.net.URI;
import java.time.Instant;
import org.springframework.http.ProblemDetail;

/**
 * Construye respuestas RFC 7807 homogéneas. Además de los campos estándar, toda respuesta incluye
 * {@code code} (contrato estable para la app) y {@code timestamp}.
 */
public final class ProblemDetailFactory {

    private static final String TYPE_BASE = "https://mediturno.dev/errors/";

    private ProblemDetailFactory() {
    }

    public static ProblemDetail of(ErrorCode code) {
        return of(code, code.defaultMessage());
    }

    public static ProblemDetail of(ErrorCode code, String detail) {
        ProblemDetail problem = ProblemDetail.forStatusAndDetail(code.status(), detail);
        problem.setTitle(code.status().getReasonPhrase());
        problem.setType(URI.create(TYPE_BASE + code.name().toLowerCase().replace('_', '-')));
        problem.setProperty("code", code.name());
        problem.setProperty("timestamp", Instant.now());
        return problem;
    }
}
