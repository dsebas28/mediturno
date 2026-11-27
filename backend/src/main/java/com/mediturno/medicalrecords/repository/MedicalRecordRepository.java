package com.mediturno.medicalrecords.repository;

import com.mediturno.medicalrecords.entity.MedicalRecord;
import java.util.Collection;
import java.util.Optional;
import java.util.Set;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MedicalRecordRepository extends JpaRepository<MedicalRecord, Long> {

    Optional<MedicalRecord> findByAppointmentId(Long appointmentId);

    boolean existsByAppointmentId(Long appointmentId);

    /** Ids de las citas (de una lista) que tienen registro de atención: evita N consultas en listados. */
    @Query("select m.appointment.id from MedicalRecord m where m.appointment.id in :ids")
    Set<Long> findAppointmentIdsWithRecord(@Param("ids") Collection<Long> ids);
}
