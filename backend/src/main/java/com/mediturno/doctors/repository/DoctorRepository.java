package com.mediturno.doctors.repository;

import com.mediturno.doctors.entity.Doctor;
import jakarta.persistence.LockModeType;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface DoctorRepository extends JpaRepository<Doctor, Long>, JpaSpecificationExecutor<Doctor> {

    /** Listados con filtros: la cuenta viene en la misma consulta; las especialidades, en lote. */
    @Override
    @EntityGraph(attributePaths = "user")
    Page<Doctor> findAll(Specification<Doctor> spec, Pageable pageable);

    Optional<Doctor> findByUserId(Long userId);

    Optional<Doctor> findByIdAndActiveTrue(Long id);

    java.util.List<Doctor> findByUserIdIn(java.util.Collection<Long> userIds);

    @Query("select count(d) > 0 from Doctor d where upper(d.licenseNumber) = upper(:license) and (:excludeId is null or d.id <> :excludeId)")
    boolean existsLicense(@Param("license") String license, @Param("excludeId") Long excludeId);

    /**
     * Bloquea la fila del médico ({@code SELECT … FOR UPDATE}) durante la reserva: dos pacientes que
     * reservan con el mismo médico a la vez se atienden en serie, y el segundo ve el turno ya tomado.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select d from Doctor d where d.id = :id")
    Optional<Doctor> findByIdForUpdate(@Param("id") Long id);
}
