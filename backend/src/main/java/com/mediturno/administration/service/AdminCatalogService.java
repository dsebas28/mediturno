package com.mediturno.administration.service;

import com.mediturno.administration.dto.AdminDtos.AdminDoctorResponse;
import com.mediturno.administration.dto.AdminDtos.AdminPatientResponse;
import com.mediturno.administration.dto.AdminDtos.AdminSpecialtyResponse;
import com.mediturno.administration.dto.AdminDtos.CreateDoctorRequest;
import com.mediturno.administration.dto.AdminDtos.CreatePatientRequest;
import com.mediturno.administration.dto.AdminDtos.SpecialtyRequest;
import com.mediturno.administration.dto.AdminDtos.UpdateDoctorRequest;
import com.mediturno.administration.dto.AdminDtos.UpdatePatientAdminRequest;
import com.mediturno.authentication.repository.RefreshTokenRepository;
import com.mediturno.common.audit.AuditService;
import com.mediturno.common.dto.PageResponse;
import com.mediturno.config.AuthProperties;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.doctors.mapper.DoctorMapper;
import com.mediturno.doctors.repository.DoctorRepository;
import com.mediturno.exceptions.BusinessRuleException;
import com.mediturno.exceptions.ConflictException;
import com.mediturno.exceptions.ErrorCode;
import com.mediturno.exceptions.ResourceNotFoundException;
import com.mediturno.patients.entity.Patient;
import com.mediturno.patients.repository.PatientRepository;
import com.mediturno.specialties.entity.Specialty;
import com.mediturno.specialties.repository.SpecialtyRepository;
import com.mediturno.users.entity.RoleName;
import com.mediturno.users.entity.User;
import com.mediturno.users.repository.RoleRepository;
import com.mediturno.users.repository.UserRepository;
import java.time.Clock;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Gestión administrativa de médicos, pacientes y especialidades.
 *
 * <p>Nada se borra físicamente: médicos, pacientes y especialidades tienen historial de citas,
 * así que "eliminar" equivale a desactivar (el historial clínico se conserva).</p>
 */
@Service
@RequiredArgsConstructor
public class AdminCatalogService {

    private final DoctorRepository doctors;
    private final PatientRepository patients;
    private final SpecialtyRepository specialties;
    private final UserRepository users;
    private final RoleRepository roles;
    private final RefreshTokenRepository refreshTokens;
    private final DoctorMapper doctorMapper;
    private final PasswordEncoder passwordEncoder;
    private final AuditService audit;
    private final AuthProperties authProperties;
    private final Clock clock;

    // ================================================================== médicos

    @Transactional(readOnly = true)
    public PageResponse<AdminDoctorResponse> doctors(String text, Pageable pageable) {
        Specification<Doctor> spec = (root, query, cb) -> text == null || text.isBlank()
                ? cb.conjunction()
                : cb.or(
                        cb.like(cb.lower(cb.concat(cb.concat(root.get("firstName"), " "), root.get("lastName"))),
                                like(text), '\\'),
                        cb.like(cb.lower(root.get("licenseNumber")), like(text), '\\'));
        return PageResponse.from(doctors.findAll(spec, pageable), this::toResponse);
    }

    @Transactional(readOnly = true)
    public AdminDoctorResponse doctor(Long id) {
        return toResponse(loadDoctor(id));
    }

    @Transactional
    public AdminDoctorResponse createDoctor(CreateDoctorRequest r) {
        requireNewEmail(r.email());
        if (doctors.existsLicense(r.licenseNumber(), null)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un médico con ese registro profesional.");
        }
        User user = users.save(User.create(r.email(), passwordEncoder.encode(r.password()),
                roles.getByName(RoleName.ROLE_DOCTOR)));
        Doctor doctor = Doctor.create(user, r.firstName(), r.lastName(), r.licenseNumber());
        doctor.updateIdentity(r.firstName(), r.lastName(), r.licenseNumber(), activeSpecialties(r.specialtyIds()));
        doctor.updateProfile(r.bio(), r.phone(), (short) r.consultationMinutes());
        doctors.save(doctor);
        audit.record("DOCTOR_CREATED", "Doctor", doctor.getId(), null);
        return toResponse(doctor);
    }

    @Transactional
    public AdminDoctorResponse updateDoctor(Long id, UpdateDoctorRequest r) {
        Doctor doctor = loadDoctor(id);
        if (doctors.existsLicense(r.licenseNumber(), id)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un médico con ese registro profesional.");
        }
        doctor.updateIdentity(r.firstName(), r.lastName(), r.licenseNumber(), activeSpecialties(r.specialtyIds()));
        doctor.updateProfile(r.bio(), r.phone(), (short) r.consultationMinutes());
        doctor.setActive(r.active());
        audit.record("DOCTOR_UPDATED", "Doctor", id, Map.of("active", r.active()));
        return toResponse(doctor);
    }

    // ================================================================== pacientes

    @Transactional(readOnly = true)
    public PageResponse<AdminPatientResponse> patients(String text, Pageable pageable) {
        Specification<Patient> spec = (root, query, cb) -> text == null || text.isBlank()
                ? cb.conjunction()
                : cb.or(
                        cb.like(cb.lower(cb.concat(cb.concat(root.get("firstName"), " "), root.get("lastName"))),
                                like(text), '\\'),
                        cb.like(cb.lower(root.get("documentNumber")), like(text), '\\'),
                        cb.like(cb.lower(root.get("user").get("email")), like(text), '\\'));
        return PageResponse.from(patients.findAll(spec, pageable), AdminCatalogService::toResponse);
    }

    @Transactional(readOnly = true)
    public AdminPatientResponse patient(Long id) {
        return toResponse(loadPatient(id));
    }

    /** Alta asistida (p. ej. en recepción). Exige confirmar que el paciente autorizó el tratamiento de datos. */
    @Transactional
    public AdminPatientResponse createPatient(CreatePatientRequest r) {
        requireNewEmail(r.email());
        String document = r.documentNumber().trim().toUpperCase();
        if (patients.existsByDocumentTypeAndDocumentNumber(r.documentType(), document)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un paciente con ese documento.");
        }
        User user = User.create(r.email(), passwordEncoder.encode(r.password()), roles.getByName(RoleName.ROLE_PATIENT));
        user.acceptConsent(authProperties.consentVersion(), clock.instant());
        users.save(user);
        Patient patient = patients.save(Patient.register(user, r.firstName(), r.lastName(), r.documentType(), document,
                r.phone(), r.birthDate()));
        audit.record("PATIENT_CREATED_BY_ADMIN", "Patient", patient.getId(), null);
        return toResponse(patient);
    }

    @Transactional
    public AdminPatientResponse updatePatient(Long id, UpdatePatientAdminRequest r) {
        Patient patient = loadPatient(id);
        String document = r.documentNumber().trim().toUpperCase();
        if (patients.existsDocumentForOther(r.documentType(), document, id)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe un paciente con ese documento.");
        }
        patient.correctDocument(r.documentType(), document);
        patient.updateProfile(r.firstName(), r.lastName(), r.phone(), r.birthDate(), r.gender(), r.eps(),
                patient.getEmergencyContactName(), patient.getEmergencyContactPhone());
        User user = patient.getUser();
        if (user.isEnabled() != r.enabled()) {
            user.setEnabled(r.enabled());
            if (!r.enabled()) {
                refreshTokens.revokeAllForUser(user.getId(), clock.instant());
            }
        }
        audit.record("PATIENT_UPDATED_BY_ADMIN", "Patient", id, Map.of("enabled", r.enabled()));
        return toResponse(patient);
    }

    // ================================================================== especialidades

    @Transactional(readOnly = true)
    public List<AdminSpecialtyResponse> specialties() {
        return specialties.findAllForAdmin();
    }

    @Transactional
    public AdminSpecialtyResponse createSpecialty(SpecialtyRequest r) {
        if (specialties.existsByNameIgnoreCase(r.name().trim(), null)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una especialidad con ese nombre.");
        }
        Specialty specialty = Specialty.create(r.name(), r.description(), r.icon());
        specialty.setActive(r.active());
        specialties.save(specialty);
        audit.record("SPECIALTY_CREATED", "Specialty", specialty.getId(), null);
        return find(specialty.getId());
    }

    @Transactional
    public AdminSpecialtyResponse updateSpecialty(Long id, SpecialtyRequest r) {
        Specialty specialty = specialties.findById(id).orElseThrow(() -> new ResourceNotFoundException("Especialidad"));
        if (specialties.existsByNameIgnoreCase(r.name().trim(), id)) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una especialidad con ese nombre.");
        }
        specialty.update(r.name(), r.description(), r.icon());
        specialty.setActive(r.active());
        specialties.flush();
        audit.record("SPECIALTY_UPDATED", "Specialty", id, Map.of("active", r.active()));
        return find(id);
    }

    // ================================================================== helpers

    private AdminSpecialtyResponse find(Long id) {
        return specialties.findAllForAdmin().stream().filter(s -> s.id().equals(id)).findFirst()
                .orElseThrow(() -> new ResourceNotFoundException("Especialidad"));
    }

    private Set<Specialty> activeSpecialties(Set<Long> ids) {
        List<Specialty> found = specialties.findAllById(ids);
        if (found.size() != ids.size() || found.stream().anyMatch(s -> !s.isActive())) {
            throw new BusinessRuleException("Alguna especialidad no existe o está inactiva.");
        }
        return new HashSet<>(found);
    }

    private void requireNewEmail(String email) {
        if (users.existsByEmail(User.normalizeEmail(email))) {
            throw new ConflictException(ErrorCode.DUPLICATE_RESOURCE, "Ya existe una cuenta registrada con ese correo.");
        }
    }

    private Doctor loadDoctor(Long id) {
        return doctors.findById(id).orElseThrow(() -> new ResourceNotFoundException("Médico"));
    }

    private Patient loadPatient(Long id) {
        return patients.findById(id).orElseThrow(() -> new ResourceNotFoundException("Paciente"));
    }

    private static String like(String text) {
        return "%" + text.trim().toLowerCase().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
    }

    private AdminDoctorResponse toResponse(Doctor d) {
        return new AdminDoctorResponse(d.getId(), d.getUser().getId(), d.getUser().getEmail(), d.getFirstName(),
                d.getLastName(), d.getLicenseNumber(), d.getPhone(), d.getBio(), d.getConsultationMinutes(),
                d.isActive(), d.getSpecialties().stream().map(doctorMapper::toRef).toList());
    }

    private static AdminPatientResponse toResponse(Patient p) {
        return new AdminPatientResponse(p.getId(), p.getUser().getId(), p.getUser().getEmail(), p.getFirstName(),
                p.getLastName(), p.getDocumentType(), p.getDocumentNumber(), p.getBirthDate(), p.getPhone(),
                p.getGender(), p.getEps(), p.getUser().isEnabled());
    }
}
