package com.mediturno.notifications.service;

import com.mediturno.appointments.entity.Appointment;
import com.mediturno.appointments.repository.AppointmentRepository;
import com.mediturno.appointments.service.AppointmentEvent;
import com.mediturno.config.AppProperties;
import com.mediturno.config.NotificationProperties;
import com.mediturno.notifications.entity.Notification;
import com.mediturno.notifications.entity.NotificationType;
import com.mediturno.notifications.repository.NotificationRepository;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * Traduce cada {@link AppointmentEvent} en notificaciones para paciente y médico, y programa los
 * recordatorios. No envía nada: solo crea filas que el despachador entrega.
 */
@Service
@RequiredArgsConstructor
public class AppointmentNotifier {

    private static final Locale ES_CO = Locale.forLanguageTag("es-CO");
    private static final DateTimeFormatter WHEN =
            DateTimeFormatter.ofPattern("EEEE d 'de' MMMM 'a las' h:mm a", ES_CO);

    private final AppointmentRepository appointments;
    private final NotificationRepository notifications;
    private final NotificationProperties properties;
    private final AppProperties appProperties;
    private final Clock clock;

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void handle(AppointmentEvent event) {
        Appointment a = appointments.findDetailById(event.appointmentId()).orElse(null);
        if (a == null) {
            return;
        }
        Instant now = clock.instant();
        Long patient = a.getPatient().getUser().getId();
        Long doctor = a.getDoctor().getUser().getId();
        String when = WHEN.format(a.getStartAt().atZone(ZoneId.of(appProperties.timezone())));
        String doctorName = "Dr(a). " + a.getDoctor().getFirstName() + " " + a.getDoctor().getLastName();
        String patientName = a.getPatient().getFirstName() + " " + a.getPatient().getLastName();
        String specialty = a.getSpecialty().getName();

        List<Notification> out = new ArrayList<>();
        switch (event.type()) {
            case CREATED -> {
                out.add(now(patient, a, NotificationType.APPOINTMENT_CREATED, "Cita reservada",
                        "Tu cita de %s con %s el %s quedó registrada y está pendiente de confirmación."
                                .formatted(specialty, doctorName, when), now));
                out.add(now(doctor, a, NotificationType.APPOINTMENT_CREATED, "Nueva cita por confirmar",
                        "%s reservó una cita para el %s.".formatted(patientName, when), now));
                out.addAll(reminders(patient, a, doctorName, when, now));
            }
            case RESCHEDULED -> {
                if (a.getRescheduledFrom() != null) {
                    notifications.skipPendingReminders(a.getRescheduledFrom().getId());
                }
                out.add(now(patient, a, NotificationType.APPOINTMENT_RESCHEDULED, "Cita reprogramada",
                        "Tu cita con %s quedó para el %s. Está pendiente de confirmación.".formatted(doctorName, when),
                        now));
                out.add(now(doctor, a, NotificationType.APPOINTMENT_RESCHEDULED, "Cita reprogramada",
                        "%s movió su cita al %s.".formatted(patientName, when), now));
                out.addAll(reminders(patient, a, doctorName, when, now));
            }
            case CONFIRMED -> out.add(now(patient, a, NotificationType.APPOINTMENT_CONFIRMED, "Cita confirmada",
                    "%s confirmó tu cita del %s.".formatted(doctorName, when), now));
            case CANCELLED -> {
                notifications.skipPendingReminders(a.getId());
                String reason = a.getCancellationReason() == null ? "" : " Motivo: " + a.getCancellationReason();
                Long actor = event.actorUserId();
                if (!patient.equals(actor)) {
                    out.add(now(patient, a, NotificationType.APPOINTMENT_CANCELLED, "Tu cita fue cancelada",
                            "La cita del %s con %s fue cancelada.%s".formatted(when, doctorName, reason), now));
                }
                if (!doctor.equals(actor)) {
                    out.add(now(doctor, a, NotificationType.APPOINTMENT_CANCELLED, "Cita cancelada",
                            "Se canceló la cita de %s del %s.%s".formatted(patientName, when, reason), now));
                }
            }
            case COMPLETED, NO_SHOW -> notifications.skipPendingReminders(a.getId());
        }
        notifications.saveAll(out);
    }

    /** Recordatorios para el paciente según {@code app.notifications.reminder-offsets}, solo si aún están en el futuro. */
    private List<Notification> reminders(Long patient, Appointment a, String doctorName, String when, Instant now) {
        List<Notification> list = new ArrayList<>();
        for (Duration offset : properties.reminderOffsets()) {
            Instant at = a.getStartAt().minus(offset);
            if (at.isAfter(now)) {
                String title = offset.toHours() >= 24 ? "Tu cita es mañana" : "Tu cita es pronto";
                list.add(Notification.schedule(patient, a.getId(), NotificationType.APPOINTMENT_REMINDER, title,
                        "Recuerda tu cita con %s el %s.".formatted(doctorName, when), at, now));
            }
        }
        return list;
    }

    private static Notification now(Long userId, Appointment a, NotificationType type, String title, String body,
                                     Instant now) {
        return Notification.schedule(userId, a.getId(), type, title, body, now, now);
    }
}
