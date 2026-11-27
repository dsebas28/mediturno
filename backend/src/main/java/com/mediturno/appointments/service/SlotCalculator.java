package com.mediturno.appointments.service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/**
 * Calcula los turnos disponibles de un médico. Función pura: sin base de datos ni reloj propio,
 * lo que permite probar cada regla de forma aislada.
 *
 * <p>Turnos libres = (franjas semanales vigentes + franjas extra del día)
 * − bloqueos − citas activas − turnos que empiezan antes de {@code earliestStart}.</p>
 *
 * <p>Las horas de las reglas son locales del consultorio ({@code zone}); el resultado son instantes.</p>
 */
public final class SlotCalculator {

    private SlotCalculator() {
    }

    /** Franja semanal: {@code dayOfWeek} ISO (1 = lunes), vigente entre {@code validFrom} y {@code validTo}. */
    public record WeeklyRule(int dayOfWeek, LocalTime start, LocalTime end, int slotMinutes,
                             LocalDate validFrom, LocalDate validTo) {

        boolean appliesTo(LocalDate date) {
            return date.getDayOfWeek().getValue() == dayOfWeek
                    && !date.isBefore(validFrom)
                    && (validTo == null || !date.isAfter(validTo));
        }
    }

    /** Excepción de fecha: bloqueo (con o sin horas) o franja extra (con horas y duración). */
    public record DateException(LocalDate date, LocalTime start, LocalTime end, boolean blocked,
                                Integer slotMinutes) {

        boolean isWholeDay() {
            return start == null;
        }
    }

    /** Intervalo ocupado por una cita activa. */
    public record Busy(Instant start, Instant end) {
    }

    public record Slot(Instant start, Instant end) {
        boolean overlaps(Instant otherStart, Instant otherEnd) {
            return start.isBefore(otherEnd) && otherStart.isBefore(end);
        }
    }

    /**
     * @param from          primer día (incluido)
     * @param to            último día (incluido)
     * @param earliestStart ningún turno puede empezar antes de este instante (ahora + anticipación mínima)
     * @return turnos libres por fecha, en orden; los días sin turnos no aparecen
     */
    public static Map<LocalDate, List<Slot>> compute(LocalDate from, LocalDate to, ZoneId zone,
                                                     Collection<WeeklyRule> rules,
                                                     Collection<DateException> exceptions,
                                                     Collection<Busy> busy,
                                                     Instant earliestStart) {
        Map<LocalDate, List<Slot>> result = new LinkedHashMap<>();
        for (LocalDate date = from; !date.isAfter(to); date = date.plusDays(1)) {
            List<Slot> slots = slotsFor(date, zone, rules, exceptions, busy, earliestStart);
            if (!slots.isEmpty()) {
                result.put(date, slots);
            }
        }
        return result;
    }

    private static List<Slot> slotsFor(LocalDate date, ZoneId zone, Collection<WeeklyRule> rules,
                                       Collection<DateException> exceptions, Collection<Busy> busy,
                                       Instant earliestStart) {
        List<DateException> today = exceptions.stream().filter(e -> e.date().equals(date)).toList();
        if (today.stream().anyMatch(e -> e.blocked() && e.isWholeDay())) {
            return List.of();
        }

        // TreeMap por inicio: deduplica turnos idénticos de franjas que coinciden y los ordena.
        TreeMap<Instant, Slot> candidates = new TreeMap<>();
        for (WeeklyRule rule : rules) {
            if (rule.appliesTo(date)) {
                generate(date, zone, rule.start(), rule.end(), rule.slotMinutes(), candidates);
            }
        }
        for (DateException extra : today) {
            if (!extra.blocked() && !extra.isWholeDay() && extra.slotMinutes() != null) {
                generate(date, zone, extra.start(), extra.end(), extra.slotMinutes(), candidates);
            }
        }

        List<Slot> free = new ArrayList<>();
        for (Slot slot : candidates.values()) {
            if (slot.start().isBefore(earliestStart)) {
                continue;
            }
            boolean blocked = today.stream()
                    .filter(e -> e.blocked() && !e.isWholeDay())
                    .anyMatch(e -> slot.overlaps(at(date, e.start(), zone), at(date, e.end(), zone)));
            boolean taken = busy.stream().anyMatch(b -> slot.overlaps(b.start(), b.end()));
            if (!blocked && !taken) {
                free.add(slot);
            }
        }
        return free;
    }

    /** Turnos consecutivos de {@code minutes} dentro de [start, end); el último debe caber completo. */
    private static void generate(LocalDate date, ZoneId zone, LocalTime start, LocalTime end, int minutes,
                                 Map<Instant, Slot> into) {
        ZonedDateTime cursor = date.atTime(start).atZone(zone);
        ZonedDateTime limit = date.atTime(end).atZone(zone);
        while (!cursor.plusMinutes(minutes).isAfter(limit)) {
            Instant slotStart = cursor.toInstant();
            into.putIfAbsent(slotStart, new Slot(slotStart, cursor.plusMinutes(minutes).toInstant()));
            cursor = cursor.plusMinutes(minutes);
        }
    }

    private static Instant at(LocalDate date, LocalTime time, ZoneId zone) {
        return date.atTime(time).atZone(zone).toInstant();
    }
}
