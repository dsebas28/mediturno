package com.mediturno.appointments.dto;

import java.time.OffsetDateTime;

public record SlotResponse(OffsetDateTime startAt, OffsetDateTime endAt) {
}
