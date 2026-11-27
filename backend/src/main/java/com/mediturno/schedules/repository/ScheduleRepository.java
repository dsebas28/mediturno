package com.mediturno.schedules.repository;

import com.mediturno.schedules.entity.Schedule;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ScheduleRepository extends JpaRepository<Schedule, Long> {

    List<Schedule> findByDoctorIdOrderByDayOfWeekAscStartTimeAsc(Long doctorId);

    /** Franjas activas vigentes desde {@code date} (las que verá el paciente). */
    @Query("""
            select s from Schedule s
            where s.doctor.id = :doctorId and s.active = true
              and (s.validTo is null or s.validTo >= :date)
            order by s.dayOfWeek, s.startTime""")
    List<Schedule> findCurrent(@Param("doctorId") Long doctorId, @Param("date") LocalDate date);

    Optional<Schedule> findByIdAndDoctorId(Long id, Long doctorId);
}
