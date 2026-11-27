package com.mediturno.users.entity;

import com.mediturno.common.entity.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.HashSet;
import java.util.Set;
import java.util.stream.Collectors;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * Cuenta de acceso. Los datos personales viven en {@code patients} / {@code doctors};
 * aquí solo hay credenciales, estado de seguridad y consentimiento.
 */
@Entity
@Table(name = "users")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class User extends BaseEntity {

    @Column(name = "email", nullable = false, length = 254)
    private String email;

    @Column(name = "password_hash", nullable = false, length = 100)
    private String passwordHash;

    @Column(name = "enabled", nullable = false)
    private boolean enabled = true;

    @Column(name = "locked", nullable = false)
    private boolean locked = false;

    @Column(name = "failed_login_attempts", nullable = false)
    private int failedLoginAttempts;

    @Column(name = "locked_until")
    private Instant lockedUntil;

    @Column(name = "last_login_at")
    private Instant lastLoginAt;

    @Column(name = "consent_accepted_at")
    private Instant consentAcceptedAt;

    @Column(name = "consent_version", length = 20)
    private String consentVersion;

    @Column(name = "deleted_at")
    private Instant deletedAt;

    @ManyToMany(fetch = FetchType.EAGER)
    @JoinTable(
            name = "user_roles",
            joinColumns = @JoinColumn(name = "user_id"),
            inverseJoinColumns = @JoinColumn(name = "role_id"))
    private Set<Role> roles = new HashSet<>();

    public static User create(String email, String passwordHash, Role role) {
        User user = new User();
        user.email = normalizeEmail(email);
        user.passwordHash = passwordHash;
        user.roles.add(role);
        return user;
    }

    /** Correo en minúsculas y sin espacios: la unicidad en BD es por {@code lower(email)}. */
    public static String normalizeEmail(String email) {
        return email == null ? null : email.trim().toLowerCase();
    }

    public Set<RoleName> roleNames() {
        return roles.stream().map(Role::getName).collect(Collectors.toUnmodifiableSet());
    }

    public boolean hasRole(RoleName roleName) {
        return roleNames().contains(roleName);
    }

    public void addRole(Role role) {
        roles.add(role);
    }

    /** Puede autenticarse: habilitada, no eliminada y sin bloqueo administrativo. */
    public boolean canLogin() {
        return enabled && !locked && deletedAt == null;
    }

    public boolean isTemporarilyLocked(Instant now) {
        return lockedUntil != null && lockedUntil.isAfter(now);
    }

    public void acceptConsent(String version, Instant at) {
        this.consentVersion = version;
        this.consentAcceptedAt = at;
    }

    public void registerSuccessfulLogin(Instant at) {
        this.failedLoginAttempts = 0;
        this.lockedUntil = null;
        this.lastLoginAt = at;
    }

    /**
     * Suma un intento fallido; al alcanzar el máximo bloquea la cuenta temporalmente.
     *
     * @return {@code true} si la cuenta quedó bloqueada con este intento
     */
    public boolean registerFailedLogin(int maxAttempts, Instant lockUntil) {
        failedLoginAttempts++;
        if (failedLoginAttempts >= maxAttempts) {
            failedLoginAttempts = 0;
            lockedUntil = lockUntil;
            return true;
        }
        return false;
    }

    /** Activa o desactiva la cuenta (gestión administrativa). */
    public void setEnabled(boolean enabled) {
        this.enabled = enabled;
    }

    /** Levanta un bloqueo temporal por intentos fallidos. */
    public void unlock() {
        this.failedLoginAttempts = 0;
        this.lockedUntil = null;
    }

    public void replaceRoles(Set<Role> newRoles) {
        roles.clear();
        roles.addAll(newRoles);
    }

    public void changePassword(String newPasswordHash) {
        this.passwordHash = newPasswordHash;
        this.failedLoginAttempts = 0;
        this.lockedUntil = null;
    }
}
