package com.mediturno.specialties.repository;

import com.mediturno.specialties.dto.SpecialtyResponse;
import com.mediturno.specialties.entity.Specialty;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface SpecialtyRepository extends JpaRepository<Specialty, Long> {

    /** Especialidades activas con el número de médicos activos que las ofrecen (una sola consulta). */
    @Query("""
            select new com.mediturno.specialties.dto.SpecialtyResponse(
                s.id, s.name, s.description, s.icon,
                (select count(d) from Doctor d join d.specialties ds where ds.id = s.id and d.active = true))
            from Specialty s
            where s.active = true
            order by s.name""")
    List<SpecialtyResponse> findActiveWithDoctorCount();

    /** Todas (activas e inactivas) con su número de médicos activos, para el panel administrativo. */
    @Query("""
            select new com.mediturno.administration.dto.AdminDtos$AdminSpecialtyResponse(
                s.id, s.name, s.description, s.icon, s.active,
                (select count(d) from Doctor d join d.specialties ds where ds.id = s.id and d.active = true))
            from Specialty s
            order by s.active desc, s.name""")
    List<com.mediturno.administration.dto.AdminDtos.AdminSpecialtyResponse> findAllForAdmin();

    @Query("select count(s) > 0 from Specialty s where lower(s.name) = lower(:name) and (:excludeId is null or s.id <> :excludeId)")
    boolean existsByNameIgnoreCase(@org.springframework.data.repository.query.Param("name") String name,
                                   @org.springframework.data.repository.query.Param("excludeId") Long excludeId);
}
