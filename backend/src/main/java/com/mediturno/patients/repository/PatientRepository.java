package com.mediturno.patients.repository;

import com.mediturno.patients.entity.DocumentType;
import com.mediturno.patients.entity.Patient;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PatientRepository extends JpaRepository<Patient, Long>, JpaSpecificationExecutor<Patient> {

    /** Listado administrativo: la cuenta (correo, estado) viene en la misma consulta. */
    @Override
    @EntityGraph(attributePaths = "user")
    Page<Patient> findAll(Specification<Patient> spec, Pageable pageable);

    List<Patient> findByUserIdIn(Collection<Long> userIds);

    @Query("""
            select count(p) > 0 from Patient p
            where p.documentType = :type and p.documentNumber = :number and p.id <> :excludeId""")
    boolean existsDocumentForOther(@Param("type") DocumentType type,
                                   @Param("number") String number,
                                   @Param("excludeId") Long excludeId);

    boolean existsByDocumentTypeAndDocumentNumber(DocumentType documentType, String documentNumber);

    Optional<Patient> findByUserId(Long userId);
}
