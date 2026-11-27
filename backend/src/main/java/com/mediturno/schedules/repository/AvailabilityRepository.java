package com.mediturno.schedules.repository;

import com.mediturno.schedules.entity.Availability;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AvailabilityRepository extends JpaRepository<Availability, Long> {

    List<Availability> findByDoctorIdAndDateBetweenOrderByDateAscStartTimeAsc(
            Long doctorId, LocalDate from, LocalDate to);

    Optional<Availability> findByIdAndDoctorId(Long id, Long doctorId);
}
