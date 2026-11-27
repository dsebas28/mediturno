package com.mediturno.administration.dto;

import com.mediturno.authentication.dto.PasswordPolicy;
import com.mediturno.patients.entity.DocumentType;
import com.mediturno.patients.entity.Gender;
import com.mediturno.specialties.dto.SpecialtyRef;
import com.mediturno.users.entity.RoleName;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Contratos del panel administrativo. */
public final class AdminDtos {

    private AdminDtos() {
    }

    // ================================================================== dashboard

    public record DashboardResponse(
            Totals totals,
            long appointmentsToday,
            Map<String, Long> appointmentsByStatus,
            List<MonthlyStat> monthly,
            List<SpecialtyStat> topSpecialties) {
    }

    public record Totals(long patients, long doctors, long specialties, long appointments) {
    }

    /** @param month {@code yyyy-MM} · @param label abreviatura en español ("nov") */
    public record MonthlyStat(String month, String label, long total, long completed, long cancelled) {
    }

    public record SpecialtyStat(String name, long appointments) {
    }

    // ================================================================== usuarios

    public record AdminUserResponse(
            Long id,
            String email,
            String displayName,
            List<String> roles,
            boolean enabled,
            boolean temporarilyLocked,
            Instant lastLoginAt,
            Instant createdAt) {
    }

    public record UserStatusRequest(@NotNull(message = "El estado es obligatorio") Boolean enabled) {
    }

    public record UserRolesRequest(@NotEmpty(message = "El usuario debe tener al menos un rol") Set<RoleName> roles) {
    }

    // ================================================================== médicos

    public record AdminDoctorResponse(
            Long id,
            Long userId,
            String email,
            String firstName,
            String lastName,
            String licenseNumber,
            String phone,
            String bio,
            int consultationMinutes,
            boolean active,
            List<SpecialtyRef> specialties) {
    }

    public record CreateDoctorRequest(
            @NotBlank(message = "El correo es obligatorio") @Email(message = "El correo no es válido")
            @Size(max = 254) String email,
            @NotBlank(message = "La contraseña temporal es obligatoria")
            @Pattern(regexp = PasswordPolicy.REGEX, message = PasswordPolicy.MESSAGE) String password,
            @NotBlank(message = "El nombre es obligatorio") @Size(max = 80) String firstName,
            @NotBlank(message = "El apellido es obligatorio") @Size(max = 80) String lastName,
            @NotBlank(message = "El registro médico es obligatorio")
            @Pattern(regexp = "^[A-Za-z0-9-]{3,30}$", message = "Registro inválido (3 a 30 letras, números o guiones)")
            String licenseNumber,
            @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos") String phone,
            @Size(max = 2000) String bio,
            @Min(10) @Max(240) int consultationMinutes,
            @NotEmpty(message = "Selecciona al menos una especialidad") Set<Long> specialtyIds) {

        @Override
        public String toString() {
            return "CreateDoctorRequest[email=" + email + ", password=***]";
        }
    }

    public record UpdateDoctorRequest(
            @NotBlank(message = "El nombre es obligatorio") @Size(max = 80) String firstName,
            @NotBlank(message = "El apellido es obligatorio") @Size(max = 80) String lastName,
            @NotBlank(message = "El registro médico es obligatorio")
            @Pattern(regexp = "^[A-Za-z0-9-]{3,30}$", message = "Registro inválido (3 a 30 letras, números o guiones)")
            String licenseNumber,
            @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos") String phone,
            @Size(max = 2000) String bio,
            @Min(10) @Max(240) int consultationMinutes,
            @NotEmpty(message = "Selecciona al menos una especialidad") Set<Long> specialtyIds,
            boolean active) {
    }

    // ================================================================== pacientes

    public record AdminPatientResponse(
            Long id,
            Long userId,
            String email,
            String firstName,
            String lastName,
            DocumentType documentType,
            String documentNumber,
            LocalDate birthDate,
            String phone,
            Gender gender,
            String eps,
            boolean enabled) {
    }

    public record CreatePatientRequest(
            @NotBlank(message = "El correo es obligatorio") @Email(message = "El correo no es válido")
            @Size(max = 254) String email,
            @NotBlank(message = "La contraseña temporal es obligatoria")
            @Pattern(regexp = PasswordPolicy.REGEX, message = PasswordPolicy.MESSAGE) String password,
            @NotBlank(message = "El nombre es obligatorio") @Size(max = 80) String firstName,
            @NotBlank(message = "El apellido es obligatorio") @Size(max = 80) String lastName,
            @NotNull(message = "El tipo de documento es obligatorio") DocumentType documentType,
            @NotBlank(message = "El número de documento es obligatorio")
            @Pattern(regexp = "^[A-Za-z0-9]{4,20}$", message = "El documento debe tener entre 4 y 20 letras o números")
            String documentNumber,
            @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos") String phone,
            @Past(message = "La fecha de nacimiento debe ser anterior a hoy") LocalDate birthDate,
            @AssertTrue(message = "Confirma que el paciente autorizó el tratamiento de sus datos (Ley 1581)")
            boolean consentObtained) {

        @Override
        public String toString() {
            return "CreatePatientRequest[email=" + email + ", password=***]";
        }
    }

    public record UpdatePatientAdminRequest(
            @NotBlank(message = "El nombre es obligatorio") @Size(max = 80) String firstName,
            @NotBlank(message = "El apellido es obligatorio") @Size(max = 80) String lastName,
            @NotNull(message = "El tipo de documento es obligatorio") DocumentType documentType,
            @NotBlank(message = "El número de documento es obligatorio")
            @Pattern(regexp = "^[A-Za-z0-9]{4,20}$", message = "El documento debe tener entre 4 y 20 letras o números")
            String documentNumber,
            @Pattern(regexp = "^$|^\\+?[0-9]{7,15}$", message = "El teléfono debe tener entre 7 y 15 dígitos") String phone,
            @Past(message = "La fecha de nacimiento debe ser anterior a hoy") LocalDate birthDate,
            Gender gender,
            @Size(max = 100) String eps,
            boolean enabled) {
    }

    // ================================================================== especialidades

    public record AdminSpecialtyResponse(Long id, String name, String description, String icon, boolean active,
                                         long doctorCount) {
    }

    public record SpecialtyRequest(
            @NotBlank(message = "El nombre es obligatorio") @Size(max = 100) String name,
            @Size(max = 500) String description,
            @Pattern(regexp = "^$|^[a-z_]{2,50}$", message = "Ícono inválido") String icon,
            boolean active) {
    }
}
