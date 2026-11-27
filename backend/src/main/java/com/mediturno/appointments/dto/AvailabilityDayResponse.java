package com.mediturno.appointments.dto;

import java.time.LocalDate;
import java.util.List;

/** Turnos libres de un día (hora local del consultorio). */
public record AvailabilityDayResponse(LocalDate date, List<SlotResponse> slots) {
}
