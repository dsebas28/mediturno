package com.mediturno.exceptions;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import java.sql.SQLException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.MediaType;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * Verifica que cada tipo de error se traduzca al ProblemDetail (RFC 7807) esperado,
 * sin filtrar detalles internos.
 */
class GlobalExceptionHandlerTest {

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(new FakeController())
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
    }

    @Test
    void notFoundReturns404WithCode() throws Exception {
        mockMvc.perform(get("/fake/not-found"))
                .andExpect(status().isNotFound())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"))
                .andExpect(jsonPath("$.detail").value("Médico no encontrado."))
                .andExpect(jsonPath("$.status").value(404))
                .andExpect(jsonPath("$.timestamp").exists());
    }

    @Test
    void invalidBodyReturnsFieldErrors() throws Exception {
        mockMvc.perform(post("/fake/validate")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"\",\"email\":\"no-es-correo\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
                .andExpect(jsonPath("$.errors.length()").value(2))
                .andExpect(jsonPath("$.errors[0].field").value("email"))
                .andExpect(jsonPath("$.errors[0].message").value("El correo no es válido"))
                .andExpect(jsonPath("$.errors[1].field").value("name"));
    }

    @Test
    void malformedJsonReturns400WithoutParserDetails() throws Exception {
        mockMvc.perform(post("/fake/validate")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{ esto no es json"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"))
                .andExpect(content().string(not(containsString("Jackson"))));
    }

    @Test
    void doctorOverlapConstraintBecomesSlotUnavailable() throws Exception {
        mockMvc.perform(get("/fake/db").param("constraint", "ex_appointments_doctor_overlap").param("state", "23P01"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SLOT_UNAVAILABLE"))
                .andExpect(content().string(not(containsString("ex_appointments"))));
    }

    @Test
    void unknownUniqueViolationBecomesDuplicate() throws Exception {
        mockMvc.perform(get("/fake/db").param("constraint", "uq_desconocida").param("state", "23505"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("DUPLICATE_RESOURCE"));
    }

    @Test
    void foreignKeyViolationBecomesBusinessRule() throws Exception {
        mockMvc.perform(get("/fake/db").param("constraint", "fk_x").param("state", "23503"))
                .andExpect(status().isUnprocessableEntity())
                .andExpect(jsonPath("$.code").value("BUSINESS_RULE_VIOLATION"));
    }

    @Test
    void optimisticLockReturnsConcurrentModification() throws Exception {
        mockMvc.perform(get("/fake/optimistic"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("CONCURRENT_MODIFICATION"));
    }

    @Test
    void accessDeniedReturns403() throws Exception {
        mockMvc.perform(get("/fake/forbidden"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
    }

    @Test
    void unexpectedErrorHidesInternalMessage() throws Exception {
        mockMvc.perform(get("/fake/boom"))
                .andExpect(status().isInternalServerError())
                .andExpect(jsonPath("$.code").value("INTERNAL_ERROR"))
                .andExpect(content().string(not(containsString("secreto"))));
    }

    // ------------------------------------------------------------------ controlador falso

    record FakeRequest(
            @NotBlank(message = "El nombre es obligatorio") String name,
            @Email(message = "El correo no es válido") String email) {
    }

    @RestController
    static class FakeController {

        @GetMapping("/fake/not-found")
        void notFound() {
            throw new ResourceNotFoundException("Médico");
        }

        @PostMapping("/fake/validate")
        void validate(@Valid @RequestBody FakeRequest request) {
        }

        @GetMapping("/fake/db")
        void db(@RequestParam String constraint, @RequestParam String state) {
            SQLException sql = new SQLException("detalle interno de postgres", state);
            throw new DataIntegrityViolationException("fallo",
                    new org.hibernate.exception.ConstraintViolationException("fallo", sql, constraint));
        }

        @GetMapping("/fake/optimistic")
        void optimistic() {
            throw new ObjectOptimisticLockingFailureException(Object.class, 1L);
        }

        @GetMapping("/fake/forbidden")
        void forbidden() {
            throw new AccessDeniedException("denegado");
        }

        @GetMapping("/fake/boom")
        void boom() {
            throw new IllegalStateException("secreto interno");
        }
    }
}
