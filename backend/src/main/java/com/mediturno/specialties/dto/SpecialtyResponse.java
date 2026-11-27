package com.mediturno.specialties.dto;

/** Especialidad para el catálogo y el filtro del buscador. */
public record SpecialtyResponse(Long id, String name, String description, String icon, long doctorCount) {
}
