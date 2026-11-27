package com.mediturno.users.repository;

import com.mediturno.exceptions.ApiException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.users.entity.Role;
import com.mediturno.users.entity.RoleName;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface RoleRepository extends JpaRepository<Role, Long> {

    Optional<Role> findByName(RoleName name);

    /** Los roles son datos de referencia de Flyway: si falta uno, la instalación está corrupta. */
    default Role getByName(RoleName name) {
        return findByName(name).orElseThrow(() -> new ApiException(ErrorCode.INTERNAL_ERROR));
    }
}
