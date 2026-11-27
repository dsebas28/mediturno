package com.mediturno.doctors.repository;

import com.mediturno.doctors.entity.Doctor;
import com.mediturno.specialties.entity.Specialty;
import jakarta.persistence.criteria.Expression;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.Predicate;
import java.util.ArrayList;
import java.util.List;
import org.springframework.data.jpa.domain.Specification;

/** Filtros dinámicos del buscador de médicos. */
public final class DoctorSpecifications {

    private DoctorSpecifications() {
    }

    /**
     * Médicos activos, opcionalmente filtrados por especialidad y por nombre/apellido
     * (sin distinguir mayúsculas; el texto se escapa para que % y _ no actúen como comodines).
     */
    public static Specification<Doctor> search(Long specialtyId, String text) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.isTrue(root.get("active")));

            if (specialtyId != null) {
                Join<Doctor, Specialty> specialty = root.join("specialties");
                predicates.add(cb.equal(specialty.get("id"), specialtyId));
            }
            if (text != null && !text.isBlank()) {
                String pattern = "%" + escapeLike(text.trim().toLowerCase()) + "%";
                Expression<String> fullName = cb.lower(
                        cb.concat(cb.concat(root.get("firstName"), " "), root.get("lastName")));
                predicates.add(cb.like(fullName, pattern, '\\'));
            }
            return cb.and(predicates.toArray(Predicate[]::new));
        };
    }

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
