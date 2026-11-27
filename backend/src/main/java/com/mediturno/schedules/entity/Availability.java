package com.mediturno.schedules.entity;

import com.mediturno.common.entity.BaseEntity;
import com.mediturno.doctors.entity.Doctor;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.time.LocalTime;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** Excepción de agenda en una fecha concreta (bloqueo o franja extra). */
@Entity
@Table(name = "availability")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Availability extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "doctor_id", nullable = false, updatable = false)
    private Doctor doctor;

    @Column(name = "date", nullable = false)
    private LocalDate date;

    @Column(name = "start_time")
    private LocalTime startTime;

    @Column(name = "end_time")
    private LocalTime endTime;

    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 10)
    private AvailabilityType type;

    @Column(name = "slot_minutes")
    private Short slotMinutes;

    @Column(name = "reason", length = 255)
    private String reason;

    public static Availability create(Doctor doctor, LocalDate date, LocalTime start, LocalTime end,
                                      AvailabilityType type, Integer slotMinutes, String reason) {
        Availability availability = new Availability();
        availability.doctor = doctor;
        availability.date = date;
        availability.startTime = start;
        availability.endTime = end;
        availability.type = type;
        availability.slotMinutes = slotMinutes == null ? null : slotMinutes.shortValue();
        availability.reason = reason == null || reason.isBlank() ? null : reason.trim();
        return availability;
    }

    public boolean isWholeDay() {
        return startTime == null;
    }
}
