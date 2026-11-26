package com.mediturno.common.audit;

import java.lang.reflect.Method;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.AfterReturning;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.reflect.MethodSignature;
import org.springframework.core.DefaultParameterNameDiscoverer;
import org.springframework.core.ParameterNameDiscoverer;
import org.springframework.expression.EvaluationContext;
import org.springframework.expression.ExpressionParser;
import org.springframework.expression.spel.standard.SpelExpressionParser;
import org.springframework.expression.spel.support.SimpleEvaluationContext;
import org.springframework.stereotype.Component;

/**
 * Registra en auditoría los métodos anotados con {@link Audited} cuando terminan sin excepción.
 *
 * <p>Si el registro de auditoría falla, se informa en el log pero no se revierte ni se oculta el
 * resultado de la operación de negocio, que ya se completó.</p>
 */
@Slf4j
@Aspect
@Component
@RequiredArgsConstructor
public class AuditAspect {

    private static final ExpressionParser PARSER = new SpelExpressionParser();
    private static final ParameterNameDiscoverer PARAMETER_NAMES = new DefaultParameterNameDiscoverer();

    private final AuditService auditService;

    @AfterReturning(pointcut = "@annotation(audited)", returning = "result")
    public void audit(JoinPoint joinPoint, Audited audited, Object result) {
        try {
            Long entityId = resolveEntityId(joinPoint, audited.entityId(), result);
            auditService.record(audited.action(), blankToNull(audited.entityType()), entityId, null);
        } catch (RuntimeException ex) {
            log.error("No se pudo registrar la auditoría de la acción {}", audited.action(), ex);
        }
    }

    private static Long resolveEntityId(JoinPoint joinPoint, String expression, Object result) {
        if (expression == null || expression.isBlank()) {
            return null;
        }
        Method method = ((MethodSignature) joinPoint.getSignature()).getMethod();
        // Contexto restringido: sin acceso a tipos, constructores ni beans (evita inyección SpEL)
        EvaluationContext context = SimpleEvaluationContext.forReadOnlyDataBinding()
                .withInstanceMethods()
                .build();
        String[] names = PARAMETER_NAMES.getParameterNames(method);
        Object[] args = joinPoint.getArgs();
        if (names != null) {
            for (int i = 0; i < names.length; i++) {
                context.setVariable(names[i], args[i]);
            }
        }
        context.setVariable("result", result);
        Object value = PARSER.parseExpression(expression).getValue(context);
        return value instanceof Number number ? number.longValue() : null;
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value;
    }
}
