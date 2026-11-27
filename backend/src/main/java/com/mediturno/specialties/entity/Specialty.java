package com.mediturno.specialties.entity;

import com.mediturno.common.entity.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** Especialidad médica (catálogo administrado por ADMIN). */
@Entity
@Table(name = "specialties")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Specialty extends BaseEntity {

    @Column(name = "name", nullable = false, length = 100)
    private String name;

    @Column(name = "description", length = 500)
    private String description;

    /** Clave de ícono que la app traduce a su propio set de íconos. */
    @Column(name = "icon", length = 50)
    private String icon;

    @Column(name = "active", nullable = false)
    private boolean active = true;

    public static Specialty create(String name, String description, String icon) {
        Specialty specialty = new Specialty();
        specialty.update(name, description, icon);
        return specialty;
    }

    public void update(String name, String description, String icon) {
        this.name = name.trim();
        this.description = description == null || description.isBlank() ? null : description.trim();
        this.icon = icon == null || icon.isBlank() ? null : icon.trim();
    }

    public void setActive(boolean active) {
        this.active = active;
    }
}
