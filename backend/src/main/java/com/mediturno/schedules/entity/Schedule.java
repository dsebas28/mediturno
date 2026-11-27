package com.mediturno.schedules.entity;

import com.mediturno.common.entity.BaseEntity;
import com.mediturno.doctors.entity.Doctor;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.time.LocalTime;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * Regla semanal de atención: "los lunes de 08:00 a 12:00, turnos de 30 min".
 * Las horas son locales del consultorio ({@code app.timezone}).
 */
@Entity
@Table(name = "schedules")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Schedule extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "doctor_id", nullable = false, updatable = false)
    private Doctor doctor;

    /** ISO-8601: 1 = lunes … 7 = domingo. */
    @Column(name = "day_of_week", nullable = false)
    private short dayOfWeek;

    @Column(name = "start_time", nullable = false)
    private LocalTime startTime;

    @Column(name = "end_time", nullable = false)
    private LocalTime endTime;

    @Column(name = "slot_minutes", nullable = false)
    private short slotMinutes;

    @Column(name = "valid_from", nullable = false)
    private LocalDate validFrom;

    @Column(name = "valid_to")
    private LocalDate validTo;

    @Column(name = "active", nullable = false)
    private boolean active = true;

    public static Schedule create(Doctor doctor, int dayOfWeek, LocalTime start, LocalTime end, int slotMinutes,
                                  LocalDate validFrom, LocalDate validTo) {
        Schedule schedule = new Schedule();
        schedule.doctor = doctor;
        schedule.apply(dayOfWeek, start, end, slotMinutes, validFrom, validTo);
        return schedule;
    }

    public void update(int dayOfWeek, LocalTime start, LocalTime end, int slotMinutes,
                       LocalDate validFrom, LocalDate validTo) {
        apply(dayOfWeek, start, end, slotMinutes, validFrom, validTo);
    }

    private void apply(int dayOfWeek, LocalTime start, LocalTime end, int slotMinutes,
                       LocalDate validFrom, LocalDate validTo) {
        this.dayOfWeek = (short) dayOfWeek;
        this.startTime = start;
        this.endTime = end;
        this.slotMinutes = (short) slotMinutes;
        this.validFrom = validFrom;
        this.validTo = validTo;
    }
}
