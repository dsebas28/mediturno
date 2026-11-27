package com.mediturno.administration.service;

import com.mediturno.administration.dto.AdminDtos.AdminUserResponse;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.audit.AuditService;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.doctors.repository.DoctorRepository;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.patients.entity.Patient;
import com.mediturno.patients.repository.PatientRepository;
import com.mediturno.security.CurrentUser;
import com.mediturno.users.entity.Role;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import com.mediturno.users.repository.RoleRepository;
import com.mediturno.users.repository.UserRepository;
import jakarta.persistence.criteria.Join;
import java.time.Clock;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Gestión de cuentas: búsqueda, activación, desbloqueo y roles. */
@Service
@RequiredArgsConstructor
public class AdminUserService {

    private final UserRepository users;
    private final RoleRepository roles;
    private final PatientRepository patients;
    private final DoctorRepository doctors;
    private final RefreshTokenRepository refreshTokens;
    private final CurrentUser currentUser;
    private final AuditService audit;
    private final Clock clock;

    @Transactional(readOnly = true)
    public PageResponse<AdminUserResponse> search(String text, RoleName role, Pageable pageable) {
        Specification<User> spec = (root, query, cb) -> {
            var predicates = new java.util.ArrayList<jakarta.persistence.criteria.Predicate>();
            predicates.add(cb.isNull(root.get("deletedAt")));
            if (text != null && !text.isBlank()) {
                predicates.add(cb.like(cb.lower(root.get("email")), "%" + text.trim().toLowerCase() + "%"));
            }
            if (role != null) {
                Join<User, Role> r = root.join("roles");
                predicates.add(cb.equal(r.get("name"), role));
                query.distinct(true);
            }
            return cb.and(predicates.toArray(jakarta.persistence.criteria.Predicate[]::new));
        };
        Page<User> page = users.findAll(spec, pageable);
        Map<Long, String> names = displayNames(page.getContent().stream().map(User::getId).toList());
        Instant now = clock.instant();
        return PageResponse.from(page, u -> toResponse(u, names.get(u.getId()), now));
    }

    /** Activa o desactiva la cuenta. Al desactivarla se cierran todas sus sesiones. */
    @Transactional
    public AdminUserResponse setEnabled(Long id, boolean enabled) {
        User user = load(id);
        if (!enabled && user.getId().equals(currentUser.require().id())) {
            throw new BusinessRuleException("No puedes desactivar tu propia cuenta.");
        }
        user.setEnabled(enabled);
        if (!enabled) {
            refreshTokens.revokeAllForUser(user.getId(), clock.instant());
        }
        audit.record(enabled ? "USER_ENABLED" : "USER_DISABLED", "User", id, null);
        return toResponse(user);
    }

    @Transactional
    public AdminUserResponse unlock(Long id) {
        User user = load(id);
        user.unlock();
        audit.record("USER_UNLOCKED", "User", id, null);
        return toResponse(user);
    }

    /**
     * Reemplaza los roles. Un rol de paciente o médico exige su perfil; un administrador no puede
     * quitarse su propio rol. Se cierran las sesiones para que el cambio aplique de inmediato.
     */
    @Transactional
    public AdminUserResponse updateRoles(Long id, Set<RoleName> requested) {
        User user = load(id);
        if (user.getId().equals(currentUser.require().id()) && !requested.contains(RoleName.ROLE_ADMIN)) {
            throw new BusinessRuleException("No puedes quitarte tu propio rol de administrador.");
        }
        if (requested.contains(RoleName.ROLE_PATIENT) && patients.findByUserId(id).isEmpty()) {
            throw new BusinessRuleException("El usuario no tiene perfil de paciente.");
        }
        if (requested.contains(RoleName.ROLE_DOCTOR) && doctors.findByUserId(id).isEmpty()) {
            throw new BusinessRuleException("El usuario no tiene perfil de médico. Créalo desde la gestión de médicos.");
        }
        Set<RoleName> before = user.roleNames();
        user.replaceRoles(requested.stream().map(roles::getByName).collect(Collectors.toSet()));
        refreshTokens.revokeAllForUser(id, clock.instant());
        audit.record("USER_ROLES_CHANGED", "User", id, Map.of(
                "before", before.stream().map(Enum::name).sorted().toList(),
                "after", requested.stream().map(Enum::name).sorted().toList()));
        return toResponse(user);
    }

    // ------------------------------------------------------------------ helpers

    private User load(Long id) {
        return users.findById(id).filter(u -> u.getDeletedAt() == null)
                .orElseThrow(() -> new ResourceNotFoundException("Usuario"));
    }

    private AdminUserResponse toResponse(User user) {
        return toResponse(user, displayNames(List.of(user.getId())).get(user.getId()), clock.instant());
    }

    private static AdminUserResponse toResponse(User u, String name, Instant now) {
        return new AdminUserResponse(u.getId(), u.getEmail(), name,
                u.roleNames().stream().map(Enum::name).sorted().toList(),
                u.isEnabled(), u.isTemporarilyLocked(now), u.getLastLoginAt(), u.getCreatedAt());
    }

    /** Nombre visible (de su perfil de paciente o médico) en dos consultas para toda la página. */
    private Map<Long, String> displayNames(List<Long> userIds) {
        Map<Long, String> names = new HashMap<>();
        if (userIds.isEmpty()) {
            return names;
        }
        for (Patient p : patients.findByUserIdIn(userIds)) {
            names.put(p.getUser().getId(), p.getFirstName() + " " + p.getLastName());
        }
        for (Doctor d : doctors.findByUserIdIn(userIds)) {
            names.put(d.getUser().getId(), "Dr(a). " + d.getFirstName() + " " + d.getLastName());
        }
        return names;
    }
}
