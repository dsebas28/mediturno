package com.mediturno.common.audit;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * Marca un método de servicio cuya ejecución exitosa debe quedar en {@code audit_logs}.
 *
 * <pre>{@code
 * @Audited(action = "APPOINTMENT_CANCELLED", entityType = "Appointment", entityId = "#id")
 * public AppointmentResponse cancel(Long id, CancelRequest request) { ... }
 * }</pre>
 *
 * <p>{@link #entityId()} es una expresión SpEL de solo lectura evaluada con los parámetros del
 * método (por nombre) y {@code #result} (valor retornado), p. ej. {@code "#result.id()"}.</p>
 */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface Audited {

    String action();

    String entityType() default "";

    String entityId() default "";
}
