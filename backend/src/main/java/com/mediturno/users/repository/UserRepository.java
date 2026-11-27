package com.mediturno.users.repository;

import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserRepository extends JpaRepository<User, Long>,
        org.springframework.data.jpa.repository.JpaSpecificationExecutor<User> {

    /** Usa {@code lower(email)} para aprovechar el índice único {@code uq_users_email_lower}. */
    @Query("select u from User u where lower(u.email) = lower(:email)")
    Optional<User> findByEmail(@Param("email") String email);

    @Query("select count(u) > 0 from User u where lower(u.email) = lower(:email)")
    boolean existsByEmail(@Param("email") String email);

    @Query("select count(u) > 0 from User u join u.roles r where r.name = :role")
    boolean existsByRole(@Param("role") RoleName role);

    /** Ids de usuarios activos con alguno de los roles indicados (destinatarios de avisos masivos). */
    @Query("""
            select distinct u.id from User u join u.roles r
            where r.name in :roles and u.enabled = true and u.locked = false and u.deletedAt is null""")
    List<Long> findActiveIdsByRoles(@Param("roles") Collection<RoleName> roles);
}
