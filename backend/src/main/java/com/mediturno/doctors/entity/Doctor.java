package com.mediturno.doctors.entity;

import com.mediturno.common.entity.BaseEntity;
import com.mediturno.specialties.entity.Specialty;
import com.mediturno.users.entity.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.OneToOne;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import java.util.LinkedHashSet;
import java.util.Set;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.BatchSize;

/** Perfil profesional del médico. */
@Entity
@Table(name = "doctors")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Doctor extends BaseEntity {

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false, updatable = false)
    private User user;

    @Column(name = "first_name", nullable = false, length = 80)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 80)
    private String lastName;

    /** Registro médico profesional (ReTHUS). */
    @Column(name = "license_number", nullable = false, length = 30)
    private String licenseNumber;

    @Column(name = "bio", length = 2000)
    private String bio;

    @Column(name = "phone", length = 20)
    private String phone;

    @Column(name = "photo_url", length = 500)
    private String photoUrl;

    /** Duración por defecto de la consulta (sugerida al crear horarios). */
    @Column(name = "consultation_minutes", nullable = false)
    private short consultationMinutes = 30;

    @Column(name = "active", nullable = false)
    private boolean active = true;

    /**
     * {@code @BatchSize}: al listar una página de médicos, sus especialidades se cargan en una sola
     * consulta adicional (evita N+1 sin paginar en memoria como haría un JOIN FETCH).
     */
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
            name = "doctor_specialties",
            joinColumns = @JoinColumn(name = "doctor_id"),
            inverseJoinColumns = @JoinColumn(name = "specialty_id"))
    @BatchSize(size = 50)
    @OrderBy("name ASC")
    private Set<Specialty> specialties = new LinkedHashSet<>();

    public static Doctor create(User user, String firstName, String lastName, String licenseNumber) {
        Doctor doctor = new Doctor();
        doctor.user = user;
        doctor.firstName = firstName.trim();
        doctor.lastName = lastName.trim();
        doctor.licenseNumber = licenseNumber.trim().toUpperCase();
        return doctor;
    }

    /** Datos que solo gestiona el administrador (verificables). */
    public void updateIdentity(String firstName, String lastName, String licenseNumber, Set<Specialty> specialties) {
        this.firstName = firstName.trim();
        this.lastName = lastName.trim();
        this.licenseNumber = licenseNumber.trim().toUpperCase();
        this.specialties.clear();
        this.specialties.addAll(specialties);
    }

    public void setActive(boolean active) {
        this.active = active;
    }

    public void updateProfile(String bio, String phone, short consultationMinutes) {
        this.bio = blankToNull(bio);
        this.phone = blankToNull(phone);
        this.consultationMinutes = consultationMinutes;
    }

    public boolean offers(Long specialtyId) {
        return specialties.stream().anyMatch(s -> s.getId().equals(specialtyId));
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
