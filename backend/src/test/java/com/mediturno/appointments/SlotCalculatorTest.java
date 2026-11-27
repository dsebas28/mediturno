package com.mediturno.appointments;

import static org.assertj.core.api.Assertions.assertThat;

import com.mediturno.appointments.service.SlotCalculator;
import com.mediturno.appointments.service.SlotCalculator.Busy;
import com.mediturno.appointments.service.SlotCalculator.DateException;
import com.mediturno.appointments.service.SlotCalculator.Slot;
import com.mediturno.appointments.service.SlotCalculator.WeeklyRule;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

class SlotCalculatorTest {

    private static final ZoneId BOGOTA = ZoneId.of("America/Bogota");
    /** Lunes. */
    private static final LocalDate MONDAY = LocalDate.of(2030, 3, 4);
    private static final Instant LONG_AGO = Instant.parse("2000-01-01T00:00:00Z");

    private static final WeeklyRule MONDAY_MORNING =
            new WeeklyRule(1, LocalTime.of(8, 0), LocalTime.of(10, 0), 30, LocalDate.of(2030, 1, 1), null);

    @Test
    void generaTurnosConsecutivosEnHoraLocal() {
        List<Slot> slots = day(List.of(MONDAY_MORNING), List.of(), List.of(), LONG_AGO);

        assertThat(slots).hasSize(4);
        // 08:00 en Bogotá (UTC-5) = 13:00 UTC
        assertThat(slots.getFirst().start()).isEqualTo(Instant.parse("2030-03-04T13:00:00Z"));
        assertThat(slots.getLast().end()).isEqualTo(Instant.parse("2030-03-04T15:00:00Z"));
    }

    @Test
    void elUltimoTurnoDebeCaberCompleto() {
        WeeklyRule rule = new WeeklyRule(1, LocalTime.of(8, 0), LocalTime.of(9, 10), 30, LocalDate.of(2030, 1, 1), null);

        assertThat(day(List.of(rule), List.of(), List.of(), LONG_AGO)).hasSize(2); // 08:00 y 08:30
    }

    @Test
    void respetaElDiaDeLaSemanaYLaVigencia() {
        WeeklyRule tuesday = new WeeklyRule(2, LocalTime.of(8, 0), LocalTime.of(10, 0), 30, LocalDate.of(2030, 1, 1), null);
        WeeklyRule expired = new WeeklyRule(1, LocalTime.of(14, 0), LocalTime.of(16, 0), 30,
                LocalDate.of(2030, 1, 1), LocalDate.of(2030, 3, 3));
        WeeklyRule future = new WeeklyRule(1, LocalTime.of(14, 0), LocalTime.of(16, 0), 30,
                LocalDate.of(2030, 3, 5), null);

        assertThat(day(List.of(tuesday, expired, future), List.of(), List.of(), LONG_AGO)).isEmpty();
    }

    @Test
    void unBloqueoDeDiaCompletoEliminaTodosLosTurnos() {
        DateException vacation = new DateException(MONDAY, null, null, true, null);

        assertThat(day(List.of(MONDAY_MORNING), List.of(vacation), List.of(), LONG_AGO)).isEmpty();
    }

    @Test
    void unBloqueoParcialEliminaSoloLosTurnosQueToca() {
        DateException meeting = new DateException(MONDAY, LocalTime.of(8, 45), LocalTime.of(9, 15), true, null);

        List<Slot> slots = day(List.of(MONDAY_MORNING), List.of(meeting), List.of(), LONG_AGO);

        // Quedan 08:00 y 09:30 (08:30 y 09:00 se solapan con 08:45–09:15)
        assertThat(slots).extracting(s -> s.start().atZone(BOGOTA).toLocalTime())
                .containsExactly(LocalTime.of(8, 0), LocalTime.of(9, 30));
    }

    @Test
    void lasCitasActivasOcupanSuTurno() {
        Busy taken = new Busy(Instant.parse("2030-03-04T13:30:00Z"), Instant.parse("2030-03-04T14:00:00Z"));

        List<Slot> slots = day(List.of(MONDAY_MORNING), List.of(), List.of(taken), LONG_AGO);

        assertThat(slots).hasSize(3).noneMatch(s -> s.start().equals(taken.start()));
    }

    @Test
    void unaFranjaExtraAgregaTurnosYSeDeduplicaConLaSemanal() {
        DateException extra = new DateException(MONDAY, LocalTime.of(9, 0), LocalTime.of(11, 0), false, 30);

        List<Slot> slots = day(List.of(MONDAY_MORNING), List.of(extra), List.of(), LONG_AGO);

        // 08:00–10:00 semanal + 09:00–11:00 extra = 08:00 … 10:30 sin duplicar 09:00 y 09:30
        assertThat(slots).hasSize(6);
    }

    @Test
    void noOfreceTurnosAntesDeLaAnticipacionMinima() {
        Instant nineAmBogota = Instant.parse("2030-03-04T14:00:00Z");

        List<Slot> slots = day(List.of(MONDAY_MORNING), List.of(), List.of(), nineAmBogota);

        assertThat(slots).extracting(s -> s.start().atZone(BOGOTA).toLocalTime())
                .containsExactly(LocalTime.of(9, 0), LocalTime.of(9, 30));
    }

    @Test
    void omiteLosDiasSinTurnosEnUnRango() {
        Map<LocalDate, List<Slot>> week = SlotCalculator.compute(MONDAY, MONDAY.plusDays(6), BOGOTA,
                List.of(MONDAY_MORNING), List.of(), List.of(), LONG_AGO);

        assertThat(week).containsOnlyKeys(MONDAY);
    }

    private static List<Slot> day(List<WeeklyRule> rules, List<DateException> exceptions, List<Busy> busy,
                                  Instant earliest) {
        return SlotCalculator.compute(MONDAY, MONDAY, BOGOTA, rules, exceptions, busy, earliest)
                .getOrDefault(MONDAY, List.of());
    }
}
