package com.mediturno.security;

import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Limpieza periódica de los contadores del rate limiter. */
@Component
@RequiredArgsConstructor
class RateLimitMaintenance {

    private final AuthRateLimitFilter rateLimitFilter;

    @Scheduled(fixedDelayString = "PT10M", initialDelayString = "PT10M")
    void evictIdleBuckets() {
        rateLimitFilter.evictIdleBuckets();
    }
}
