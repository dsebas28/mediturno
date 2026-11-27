package com.mediturno.authentication.repository;

import com.mediturno.authentication.entity.RefreshToken;
import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface RefreshTokenRepository extends JpaRepository<RefreshToken, Long> {

    /**
     * Bloquea la fila ({@code SELECT … FOR UPDATE}) para que dos refresh simultáneos con el
     * mismo token se serialicen: el segundo verá el token ya rotado.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select t from RefreshToken t join fetch t.user where t.tokenHash = :hash")
    Optional<RefreshToken> findByTokenHashForUpdate(@Param("hash") String hash);

    Optional<RefreshToken> findByTokenHash(String hash);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("update RefreshToken t set t.revokedAt = :now where t.familyId = :familyId and t.revokedAt is null")
    int revokeFamily(@Param("familyId") UUID familyId, @Param("now") Instant now);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("update RefreshToken t set t.revokedAt = :now where t.user.id = :userId and t.revokedAt is null")
    int revokeAllForUser(@Param("userId") Long userId, @Param("now") Instant now);

    /** Tokens vigentes del usuario: uno por sesión activa (el último de cada familia). */
    @Query("""
            select t from RefreshToken t
            where t.user.id = :userId and t.revokedAt is null and t.expiresAt > :now
            order by t.createdAt desc""")
    List<RefreshToken> findActiveByUser(@Param("userId") Long userId, @Param("now") Instant now);

    boolean existsByFamilyIdAndUserId(UUID familyId, Long userId);
}
