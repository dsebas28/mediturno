package com.mediturno.exceptions;

import jakarta.validation.ConstraintViolationException;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.OptimisticLockingFailureException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.lang.Nullable;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.method.annotation.HandlerMethodValidationException;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

/**
 * Manejo global de errores: toda respuesta de error es un {@link ProblemDetail} (RFC 7807)
 * con {@code code} y {@code timestamp}. Nunca se exponen trazas, SQL ni datos internos.
 */
@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler extends ResponseEntityExceptionHandler {

    /** Error de campo devuelto en {@code errors}. */
    public record FieldViolation(String field, String message) {
    }

    @ExceptionHandler(ApiException.class)
    ResponseEntity<ProblemDetail> handleApiException(ApiException ex) {
        log.debug("Error de negocio {}: {}", ex.getErrorCode(), ex.getMessage());
        return build(ProblemDetailFactory.of(ex.getErrorCode(), ex.getMessage()));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    ResponseEntity<ProblemDetail> handleDataIntegrity(DataIntegrityViolationException ex) {
        ApiException mapped = DatabaseConstraintMapper.toApiException(ex);
        log.info("Violación de integridad traducida a {} (sqlState={})",
                mapped.getErrorCode(), DatabaseConstraintMapper.sqlState(ex));
        return handleApiException(mapped);
    }

    @ExceptionHandler(OptimisticLockingFailureException.class)
    ResponseEntity<ProblemDetail> handleOptimisticLock(OptimisticLockingFailureException ex) {
        return build(ProblemDetailFactory.of(ErrorCode.CONCURRENT_MODIFICATION));
    }

    @ExceptionHandler(ConstraintViolationException.class)
    ResponseEntity<ProblemDetail> handleConstraintViolation(ConstraintViolationException ex) {
        List<FieldViolation> errors = ex.getConstraintViolations().stream()
                .map(v -> new FieldViolation(lastNode(v.getPropertyPath().toString()), v.getMessage()))
                .sorted(Comparator.comparing(FieldViolation::field))
                .toList();
        return build(validationProblem(errors));
    }

    /** Ordenamiento por una propiedad inexistente ({@code ?sort=foo}): error del cliente, no 500. */
    @ExceptionHandler(org.springframework.data.mapping.PropertyReferenceException.class)
    ResponseEntity<ProblemDetail> handleBadSort(org.springframework.data.mapping.PropertyReferenceException ex) {
        return build(ProblemDetailFactory.of(ErrorCode.MALFORMED_REQUEST, "El criterio de ordenamiento no es válido."));
    }

    @ExceptionHandler(AccessDeniedException.class)
    ResponseEntity<ProblemDetail> handleAccessDenied(AccessDeniedException ex) {
        return build(ProblemDetailFactory.of(ErrorCode.ACCESS_DENIED));
    }

    @ExceptionHandler(AuthenticationException.class)
    ResponseEntity<ProblemDetail> handleAuthentication(AuthenticationException ex) {
        return build(ProblemDetailFactory.of(ErrorCode.UNAUTHORIZED));
    }

    @ExceptionHandler(Exception.class)
    ResponseEntity<ProblemDetail> handleUnexpected(Exception ex) {
        log.error("Error no controlado", ex);
        return build(ProblemDetailFactory.of(ErrorCode.INTERNAL_ERROR));
    }

    // ------------------------------------------------- excepciones estándar de Spring MVC

    @Override
    protected ResponseEntity<Object> handleMethodArgumentNotValid(
            MethodArgumentNotValidException ex, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        List<FieldViolation> errors = ex.getBindingResult().getFieldErrors().stream()
                .map(GlobalExceptionHandler::toViolation)
                .sorted(Comparator.comparing(FieldViolation::field))
                .toList();
        return ResponseEntity.badRequest().body(validationProblem(errors));
    }

    @Override
    protected ResponseEntity<Object> handleHandlerMethodValidationException(
            HandlerMethodValidationException ex, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        List<FieldViolation> errors = ex.getParameterValidationResults().stream()
                .flatMap(result -> result.getResolvableErrors().stream()
                        .map(error -> new FieldViolation(
                                result.getMethodParameter().getParameterName(), error.getDefaultMessage())))
                .toList();
        return ResponseEntity.badRequest().body(validationProblem(errors));
    }

    @Override
    protected ResponseEntity<Object> handleHttpMessageNotReadable(
            HttpMessageNotReadableException ex, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        return ResponseEntity.badRequest().body(ProblemDetailFactory.of(ErrorCode.MALFORMED_REQUEST));
    }

    /**
     * Para el resto de excepciones estándar (404 de ruta, 405, 415…) Spring ya genera un
     * ProblemDetail; aquí solo se le añaden {@code code} y {@code timestamp} para mantener el formato.
     */
    @Override
    protected ResponseEntity<Object> handleExceptionInternal(
            Exception ex, @Nullable Object body, HttpHeaders headers, HttpStatusCode statusCode, WebRequest request) {
        if (body instanceof ProblemDetail problem && problem.getProperties() == null) {
            problem.setProperty("code", codeFor(statusCode).name());
            problem.setProperty("timestamp", java.time.Instant.now());
        }
        return super.handleExceptionInternal(ex, body, headers, statusCode, request);
    }

    // ------------------------------------------------- helpers

    private static ProblemDetail validationProblem(List<FieldViolation> errors) {
        ProblemDetail problem = ProblemDetailFactory.of(ErrorCode.VALIDATION_ERROR);
        problem.setProperty("errors", errors);
        return problem;
    }

    private static FieldViolation toViolation(FieldError error) {
        return new FieldViolation(error.getField(), error.getDefaultMessage());
    }

    private static String lastNode(String propertyPath) {
        int dot = propertyPath.lastIndexOf('.');
        return dot >= 0 ? propertyPath.substring(dot + 1) : propertyPath;
    }

    private static ErrorCode codeFor(HttpStatusCode status) {
        Map<Integer, ErrorCode> byStatus = Map.of(
                400, ErrorCode.MALFORMED_REQUEST,
                401, ErrorCode.UNAUTHORIZED,
                403, ErrorCode.ACCESS_DENIED,
                404, ErrorCode.RESOURCE_NOT_FOUND);
        return byStatus.getOrDefault(status.value(),
                status.is5xxServerError() ? ErrorCode.INTERNAL_ERROR : ErrorCode.MALFORMED_REQUEST);
    }

    private static ResponseEntity<ProblemDetail> build(ProblemDetail problem) {
        return ResponseEntity.status(HttpStatus.valueOf(problem.getStatus())).body(problem);
    }
}
