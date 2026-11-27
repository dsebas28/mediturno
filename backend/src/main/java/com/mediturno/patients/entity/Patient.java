package com.mediturno.patients.entity;

import com.mediturno.common.entity.BaseEntity;
import com.mediturno.users.entity.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import java.time.LocalDate;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** Perfil personal del paciente (datos personales; acceso restringido al titular y roles autorizados). */
@Entity
@Table(name = "patients")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class Patient extends BaseEntity {

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false, updatable = false)
    private User user;

    @Column(name = "first_name", nullable = false, length = 80)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 80)
    private String lastName;

    @Enumerated(EnumType.STRING)
    @Column(name = "document_type", nullable = false, length = 5)
    private DocumentType documentType;

    @Column(name = "document_number", nullable = false, length = 20)
    private String documentNumber;

    @Column(name = "birth_date")
    private LocalDate birthDate;

    @Column(name = "phone", length = 20)
    private String phone;

    @Enumerated(EnumType.STRING)
    @Column(name = "gender", length = 20)
    private Gender gender;

    @Column(name = "eps", length = 100)
    private String eps;

    @Column(name = "emergency_contact_name", length = 120)
    private String emergencyContactName;

    @Column(name = "emergency_contact_phone", length = 20)
    private String emergencyContactPhone;

    public static Patient register(User user, String firstName, String lastName, DocumentType documentType,
                                   String documentNumber, String phone, LocalDate birthDate) {
        Patient patient = new Patient();
        patient.user = user;
        patient.firstName = firstName.trim();
        patient.lastName = lastName.trim();
        patient.documentType = documentType;
        patient.documentNumber = documentNumber.trim().toUpperCase();
        patient.phone = phone == null || phone.isBlank() ? null : phone.trim();
        patient.birthDate = birthDate;
        return patient;
    }

    /** Corrección administrativa del documento (p. ej. error de digitación verificado). */
    public void correctDocument(DocumentType documentType, String documentNumber) {
        this.documentType = documentType;
        this.documentNumber = documentNumber.trim().toUpperCase();
    }

    /** Datos editables por el titular. El documento NO es editable: identifica a la persona. */
    public void updateProfile(String firstName, String lastName, String phone, LocalDate birthDate, Gender gender,
                              String eps, String emergencyContactName, String emergencyContactPhone) {
        this.firstName = firstName.trim();
        this.lastName = lastName.trim();
        this.phone = blankToNull(phone);
        this.birthDate = birthDate;
        this.gender = gender;
        this.eps = blankToNull(eps);
        this.emergencyContactName = blankToNull(emergencyContactName);
        this.emergencyContactPhone = blankToNull(emergencyContactPhone);
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
