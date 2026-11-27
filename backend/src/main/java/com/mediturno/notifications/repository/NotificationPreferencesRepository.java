package com.mediturno.notifications.repository;

import com.mediturno.notifications.entity.NotificationPreferences;
import org.springframework.data.jpa.repository.JpaRepository;

public interface NotificationPreferencesRepository extends JpaRepository<NotificationPreferences, Long> {
}
