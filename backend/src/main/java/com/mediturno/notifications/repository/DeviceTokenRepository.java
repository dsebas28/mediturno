package com.mediturno.notifications.repository;

import com.mediturno.notifications.entity.DeviceToken;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface DeviceTokenRepository extends JpaRepository<DeviceToken, Long> {

    List<DeviceToken> findByUserId(Long userId);

    Optional<DeviceToken> findByFcmToken(String fcmToken);

    @Modifying
    @Query("delete from DeviceToken d where d.fcmToken in :tokens")
    int deleteByTokens(@Param("tokens") Collection<String> tokens);

    @Modifying
    @Query("delete from DeviceToken d where d.fcmToken = :token and d.userId = :userId")
    int deleteForUser(@Param("token") String token, @Param("userId") Long userId);
}
