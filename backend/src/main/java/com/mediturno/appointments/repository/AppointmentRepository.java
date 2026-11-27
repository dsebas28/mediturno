package com.mediturno.appointments.repository;

import com.mediturno.appointments.dto.DoctorPatientResponse;
import com.mediturno.appointments.entity.Appointment;
import com.mediturno.appointments.entity.AppointmentStatus;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface AppointmentRepository extends JpaRepository<Appointment, Long>,
        org.springframework.data.jpa.repository.JpaSpecificationExecutor<Appointment> {

    /** Búsqueda administrativa con filtros dinámicos, trayendo las relaciones en la misma consulta. */
    @Override
    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user", "specialty"})
    Page<Appointment> findAll(org.springframework.data.jpa.domain.Specification<Appointment> spec, Pageable pageable);

    /** Detalle con sus relaciones (una sola consulta). */
    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user", "specialty"})
    @Query("select a from Appointment a where a.id = :id")
    Optional<Appointment> findDetailById(@Param("id") Long id);

    /** Citas activas del médico que se cruzan con [from, to): ocupan turnos. */
    @Query("""
            select a from Appointment a
            where a.doctor.id = :doctorId and a.status in :statuses
              and a.startAt < :to and a.endAt > :from""")
    List<Appointment> findOverlapping(@Param("doctorId") Long doctorId,
                                      @Param("from") Instant from, @Param("to") Instant to,
                                      @Param("statuses") Collection<AppointmentStatus> statuses);

    // ------------------------------------------------------------------ paciente

    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user", "specialty"})
    @Query(value = """
            select a from Appointment a
            where a.patient.id = :patientId and a.status in :statuses and a.endAt > :now
            order by a.startAt asc""",
            countQuery = """
            select count(a) from Appointment a
            where a.patient.id = :patientId and a.status in :statuses and a.endAt > :now""")
    Page<Appointment> findUpcomingForPatient(@Param("patientId") Long patientId, @Param("now") Instant now,
                                             @Param("statuses") Collection<AppointmentStatus> statuses,
                                             Pageable pageable);

    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user", "specialty"})
    @Query(value = """
            select a from Appointment a
            where a.patient.id = :patientId and (a.status not in :statuses or a.endAt <= :now)
            order by a.startAt desc""",
            countQuery = """
            select count(a) from Appointment a
            where a.patient.id = :patientId and (a.status not in :statuses or a.endAt <= :now)""")
    Page<Appointment> findHistoryForPatient(@Param("patientId") Long patientId, @Param("now") Instant now,
                                            @Param("statuses") Collection<AppointmentStatus> statuses,
                                            Pageable pageable);

    // ------------------------------------------------------------------ médico

    @EntityGraph(attributePaths = {"patient", "patient.user", "doctor", "doctor.user", "specialty"})
    @Query("""
            select a from Appointment a
            where a.doctor.id = :doctorId and a.startAt >= :from and a.startAt < :to
            order by a.startAt asc""")
    List<Appointment> findForDoctorBetween(@Param("doctorId") Long doctorId,
                                           @Param("from") Instant from, @Param("to") Instant to);

    /** Pacientes que han tenido o tienen cita con el médico (no canceladas), con su última cita. */
    @Query("""
            select new com.mediturno.appointments.dto.DoctorPatientResponse(
                p.id, p.firstName, p.lastName, p.documentType, p.documentNumber, p.phone,
                count(a), max(a.startAt))
            from Appointment a join a.patient p
            where a.doctor.id = :doctorId and a.status <> com.mediturno.appointments.entity.AppointmentStatus.CANCELLED
            group by p.id, p.firstName, p.lastName, p.documentType, p.documentNumber, p.phone
            order by max(a.startAt) desc""")
    List<DoctorPatientResponse> findPatientsOfDoctor(@Param("doctorId") Long doctorId);
}
