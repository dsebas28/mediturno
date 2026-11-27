package com.mediturno.authentication;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.mediturno.support.IntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

/** El login admite N peticiones por minuto por IP; la siguiente recibe 429 con Retry-After. */
@IntegrationTest
@TestPropertySource(properties = "app.rate-limit.auth-requests-per-minute=3")
class RateLimitIT {

    private static final String BODY = "{\"email\":\"nadie@test.dev\",\"password\":\"Incorrecta1\"}";

    @Autowired
    private MockMvc mvc;

    @Test
    void bloqueaFuerzaBrutaDeLogin() throws Exception {
        for (int i = 0; i < 3; i++) {
            mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON).content(BODY)
                            .with(r -> { r.setRemoteAddr("203.0.113.7"); return r; }))
                    .andExpect(status().isUnauthorized());
        }

        mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON).content(BODY)
                        .with(r -> { r.setRemoteAddr("203.0.113.7"); return r; }))
                .andExpect(status().isTooManyRequests())
                .andExpect(header().exists("Retry-After"))
                .andExpect(jsonPath("$.code").value("TOO_MANY_REQUESTS"));

        // Otra IP no se ve afectada
        mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON).content(BODY)
                        .with(r -> { r.setRemoteAddr("198.51.100.9"); return r; }))
                .andExpect(status().isUnauthorized());
    }
}
