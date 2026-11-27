package com.mediturno.medicalrecords.entity;

import com.mediturno.appointments.entity.Appointment;
import com.mediturno.common.entity.BaseEntity;
import com.mediturno.doctors.entity.Doctor;
import com.mediturno.patients.entity.Patient;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * Registro de la atención (dato sensible). Solo lo leen el paciente titular y el médico tratante;
 * el administrador NO tiene acceso a su contenido.
 */
@Entity
@Table(name = "medical_records")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class MedicalRecord extends BaseEntity {

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "appointment_id", nullable = false, updatable = false)
    private Appointment appointment;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "patient_id", nullable = false, updatable = false)
    private Patient patient;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "doctor_id", nullable = false, updatable = false)
    private Doctor doctor;

    @Column(name = "chief_complaint", length = 1000)
    private String chiefComplaint;

    @Column(name = "diagnosis", nullable = false, length = 2000)
    private String diagnosis;

    @Column(name = "notes", length = 4000)
    private String notes;

    @Column(name = "prescription", length = 4000)
    private String prescription;

    public static MedicalRecord of(Appointment appointment, String chiefComplaint, String diagnosis,
                                   String notes, String prescription) {
        MedicalRecord record = new MedicalRecord();
        record.appointment = appointment;
        record.patient = appointment.getPatient();
        record.doctor = appointment.getDoctor();
        record.chiefComplaint = trim(chiefComplaint);
        record.diagnosis = diagnosis.trim();
        record.notes = trim(notes);
        record.prescription = trim(prescription);
        return record;
    }

    private static String trim(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
