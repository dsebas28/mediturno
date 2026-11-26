-- =====================================================================================
-- MediTurno · V1 · Esquema inicial
-- Convenciones:
--   * PK BIGINT IDENTITY; fechas-hora en TIMESTAMPTZ (UTC); horas locales de agenda en TIME.
--   * Enumeraciones como VARCHAR + CHECK (legibles y fáciles de extender con una migración).
--   * version = bloqueo optimista de JPA.
-- =====================================================================================

-- Necesaria para restricciones EXCLUDE que mezclan igualdad (=) con solapamiento (&&).
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- -------------------------------------------------------------------------------------
-- Seguridad: usuarios y roles
-- -------------------------------------------------------------------------------------
CREATE TABLE roles (
    id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(30) NOT NULL,
    CONSTRAINT uq_roles_name UNIQUE (name),
    CONSTRAINT ck_roles_name CHECK (name IN ('ROLE_PATIENT', 'ROLE_DOCTOR', 'ROLE_ADMIN'))
);

CREATE TABLE users (
    id                    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email                 VARCHAR(254) NOT NULL,
    password_hash         VARCHAR(100) NOT NULL,
    enabled               BOOLEAN      NOT NULL DEFAULT TRUE,
    locked                BOOLEAN      NOT NULL DEFAULT FALSE,
    failed_login_attempts INTEGER      NOT NULL DEFAULT 0,
    locked_until          TIMESTAMPTZ,
    last_login_at         TIMESTAMPTZ,
    -- Ley 1581 de 2012: autorización expresa para el tratamiento de datos personales
    consent_accepted_at   TIMESTAMPTZ,
    consent_version       VARCHAR(20),
    deleted_at            TIMESTAMPTZ,  -- supresión lógica (derecho de supresión)
    created_at            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version               BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT ck_users_failed_attempts CHECK (failed_login_attempts >= 0),
    CONSTRAINT ck_users_consent CHECK ((consent_accepted_at IS NULL) = (consent_version IS NULL))
);
-- Email único sin distinguir mayúsculas
CREATE UNIQUE INDEX uq_users_email_lower ON users (lower(email));

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    role_id BIGINT NOT NULL REFERENCES roles (id) ON DELETE RESTRICT,
    CONSTRAINT pk_user_roles PRIMARY KEY (user_id, role_id)
);
CREATE INDEX ix_user_roles_role ON user_roles (role_id);

CREATE TABLE refresh_tokens (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash   CHAR(64)    NOT NULL,              -- SHA-256 en hex; el token nunca se guarda en claro
    family_id    UUID        NOT NULL,              -- detección de reutilización (rotación)
    expires_at   TIMESTAMPTZ NOT NULL,
    revoked_at   TIMESTAMPTZ,
    last_used_at TIMESTAMPTZ,
    device_info  VARCHAR(255),
    ip_address   VARCHAR(45),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_refresh_tokens_hash UNIQUE (token_hash),
    CONSTRAINT ck_refresh_tokens_expiry CHECK (expires_at > created_at)
);
CREATE INDEX ix_refresh_tokens_user ON refresh_tokens (user_id);
CREATE INDEX ix_refresh_tokens_family ON refresh_tokens (family_id);

CREATE TABLE password_reset_tokens (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash CHAR(64)    NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    used_at    TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_password_reset_tokens_hash UNIQUE (token_hash),
    CONSTRAINT ck_password_reset_tokens_expiry CHECK (expires_at > created_at)
);
CREATE INDEX ix_password_reset_tokens_user ON password_reset_tokens (user_id);

-- -------------------------------------------------------------------------------------
-- Perfiles: pacientes, médicos, especialidades
-- -------------------------------------------------------------------------------------
CREATE TABLE patients (
    id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id                 BIGINT       NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    first_name              VARCHAR(80)  NOT NULL,
    last_name               VARCHAR(80)  NOT NULL,
    document_type           VARCHAR(5)   NOT NULL,
    document_number         VARCHAR(20)  NOT NULL,
    birth_date              DATE,
    phone                   VARCHAR(20),
    gender                  VARCHAR(20),
    eps                     VARCHAR(100),
    emergency_contact_name  VARCHAR(120),
    emergency_contact_phone VARCHAR(20),
    created_at              TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version                 BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT uq_patients_user UNIQUE (user_id),
    CONSTRAINT uq_patients_document UNIQUE (document_type, document_number),
    -- CC cédula, CE cédula extranjería, TI tarjeta identidad, RC registro civil, PA pasaporte, PPT permiso protección temporal
    CONSTRAINT ck_patients_document_type CHECK (document_type IN ('CC', 'CE', 'TI', 'RC', 'PA', 'PPT')),
    CONSTRAINT ck_patients_gender CHECK (gender IS NULL OR gender IN ('FEMALE', 'MALE', 'OTHER', 'UNDISCLOSED')),
    CONSTRAINT ck_patients_birth_date CHECK (birth_date IS NULL OR birth_date >= DATE '1900-01-01')
);
CREATE INDEX ix_patients_name ON patients (lower(last_name), lower(first_name));

CREATE TABLE doctors (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id              BIGINT       NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    first_name           VARCHAR(80)  NOT NULL,
    last_name            VARCHAR(80)  NOT NULL,
    license_number       VARCHAR(30)  NOT NULL,  -- registro médico (ReTHUS)
    bio                  VARCHAR(2000),
    phone                VARCHAR(20),
    photo_url            VARCHAR(500),
    consultation_minutes SMALLINT     NOT NULL DEFAULT 30,
    active               BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version              BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT uq_doctors_user UNIQUE (user_id),
    CONSTRAINT uq_doctors_license UNIQUE (license_number),
    CONSTRAINT ck_doctors_consultation_minutes CHECK (consultation_minutes BETWEEN 10 AND 240)
);
CREATE INDEX ix_doctors_name ON doctors (lower(last_name), lower(first_name));
CREATE INDEX ix_doctors_active ON doctors (active);

CREATE TABLE specialties (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    icon        VARCHAR(50),
    active      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version     BIGINT       NOT NULL DEFAULT 0
);
CREATE UNIQUE INDEX uq_specialties_name_lower ON specialties (lower(name));

CREATE TABLE doctor_specialties (
    doctor_id    BIGINT NOT NULL REFERENCES doctors (id) ON DELETE CASCADE,
    specialty_id BIGINT NOT NULL REFERENCES specialties (id) ON DELETE RESTRICT,
    CONSTRAINT pk_doctor_specialties PRIMARY KEY (doctor_id, specialty_id)
);
CREATE INDEX ix_doctor_specialties_specialty ON doctor_specialties (specialty_id);

-- -------------------------------------------------------------------------------------
-- Agenda: reglas semanales (schedules) y excepciones por fecha (availability)
-- -------------------------------------------------------------------------------------

-- Minuto del día de una hora; IMMUTABLE para poder usarse en índices/restricciones.
CREATE FUNCTION minute_of_day(t TIME) RETURNS INTEGER
    LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
AS $$ SELECT (EXTRACT(HOUR FROM t) * 60 + EXTRACT(MINUTE FROM t))::INTEGER $$;

CREATE TABLE schedules (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_id    BIGINT      NOT NULL REFERENCES doctors (id) ON DELETE CASCADE,
    day_of_week  SMALLINT    NOT NULL,         -- ISO-8601: 1 = lunes … 7 = domingo
    start_time   TIME        NOT NULL,
    end_time     TIME        NOT NULL,
    slot_minutes SMALLINT    NOT NULL,
    valid_from   DATE        NOT NULL DEFAULT CURRENT_DATE,
    valid_to     DATE,                          -- NULL = vigente indefinidamente
    active       BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    version      BIGINT      NOT NULL DEFAULT 0,
    CONSTRAINT ck_schedules_day CHECK (day_of_week BETWEEN 1 AND 7),
    CONSTRAINT ck_schedules_time CHECK (end_time > start_time),
    CONSTRAINT ck_schedules_slot CHECK (slot_minutes BETWEEN 10 AND 240),
    CONSTRAINT ck_schedules_validity CHECK (valid_to IS NULL OR valid_to >= valid_from),
    -- Un médico no puede tener dos franjas activas solapadas el mismo día dentro del mismo periodo de vigencia
    CONSTRAINT ex_schedules_overlap EXCLUDE USING gist (
        doctor_id WITH =,
        day_of_week WITH =,
        int4range(minute_of_day(start_time), minute_of_day(end_time), '[)') WITH &&,
        daterange(valid_from, valid_to, '[]') WITH &&
    ) WHERE (active)
);
CREATE INDEX ix_schedules_doctor_day ON schedules (doctor_id, day_of_week);

CREATE TABLE availability (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_id  BIGINT       NOT NULL REFERENCES doctors (id) ON DELETE CASCADE,
    date       DATE         NOT NULL,
    start_time TIME,                            -- NULL junto con end_time = día completo
    end_time   TIME,
    type       VARCHAR(10)  NOT NULL,           -- BLOCKED resta tiempo · EXTRA añade una franja
    slot_minutes SMALLINT,                      -- solo para EXTRA
    reason     VARCHAR(255),
    created_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version    BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT ck_availability_type CHECK (type IN ('BLOCKED', 'EXTRA')),
    CONSTRAINT ck_availability_times CHECK ((start_time IS NULL) = (end_time IS NULL)
        AND (start_time IS NULL OR end_time > start_time)),
    CONSTRAINT ck_availability_extra CHECK (type = 'BLOCKED'
        OR (start_time IS NOT NULL AND slot_minutes BETWEEN 10 AND 240)),
    CONSTRAINT ck_availability_blocked_slot CHECK (type = 'EXTRA' OR slot_minutes IS NULL)
);
CREATE INDEX ix_availability_doctor_date ON availability (doctor_id, date);

-- -------------------------------------------------------------------------------------
-- Citas
-- -------------------------------------------------------------------------------------
CREATE TABLE appointments (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id           BIGINT       NOT NULL REFERENCES patients (id) ON DELETE RESTRICT,
    doctor_id            BIGINT       NOT NULL REFERENCES doctors (id) ON DELETE RESTRICT,
    specialty_id         BIGINT       NOT NULL REFERENCES specialties (id) ON DELETE RESTRICT,
    start_at             TIMESTAMPTZ  NOT NULL,
    end_at               TIMESTAMPTZ  NOT NULL,
    status               VARCHAR(15)  NOT NULL DEFAULT 'PENDING',
    reason               VARCHAR(500),
    cancellation_reason  VARCHAR(500),
    cancelled_by_user_id BIGINT REFERENCES users (id) ON DELETE SET NULL,
    cancelled_at         TIMESTAMPTZ,
    confirmed_at         TIMESTAMPTZ,
    completed_at         TIMESTAMPTZ,
    rescheduled_from_id  BIGINT REFERENCES appointments (id) ON DELETE RESTRICT,
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ  NOT NULL DEFAULT now(),
    version              BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT ck_appointments_status CHECK (status IN ('PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED', 'NO_SHOW')),
    CONSTRAINT ck_appointments_time CHECK (end_at > start_at),
    CONSTRAINT ck_appointments_cancelled CHECK (status <> 'CANCELLED' OR cancelled_at IS NOT NULL),
    CONSTRAINT ck_appointments_not_self_reschedule CHECK (rescheduled_from_id IS NULL OR rescheduled_from_id <> id),
    -- Una cita solo puede reprogramarse una vez (la nueva apunta a la original)
    CONSTRAINT uq_appointments_rescheduled_from UNIQUE (rescheduled_from_id),
    -- ANTI DOBLE RESERVA: un médico no puede tener dos citas activas solapadas
    CONSTRAINT ex_appointments_doctor_overlap EXCLUDE USING gist (
        doctor_id WITH =,
        tstzrange(start_at, end_at, '[)') WITH &&
    ) WHERE (status IN ('PENDING', 'CONFIRMED')),
    -- Un paciente tampoco puede estar en dos citas activas al mismo tiempo
    CONSTRAINT ex_appointments_patient_overlap EXCLUDE USING gist (
        patient_id WITH =,
        tstzrange(start_at, end_at, '[)') WITH &&
    ) WHERE (status IN ('PENDING', 'CONFIRMED'))
);
CREATE INDEX ix_appointments_doctor_start ON appointments (doctor_id, start_at);
CREATE INDEX ix_appointments_patient_start ON appointments (patient_id, start_at DESC);
CREATE INDEX ix_appointments_status_start ON appointments (status, start_at);
CREATE INDEX ix_appointments_specialty ON appointments (specialty_id);

-- -------------------------------------------------------------------------------------
-- Historia clínica (datos sensibles: acceso restringido a paciente dueño y médico tratante)
-- -------------------------------------------------------------------------------------
CREATE TABLE medical_records (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id BIGINT        NOT NULL REFERENCES appointments (id) ON DELETE RESTRICT,
    patient_id     BIGINT        NOT NULL REFERENCES patients (id) ON DELETE RESTRICT,
    doctor_id      BIGINT        NOT NULL REFERENCES doctors (id) ON DELETE RESTRICT,
    chief_complaint VARCHAR(1000),
    diagnosis      VARCHAR(2000) NOT NULL,
    notes          VARCHAR(4000),
    prescription   VARCHAR(4000),
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ   NOT NULL DEFAULT now(),
    version        BIGINT        NOT NULL DEFAULT 0,
    CONSTRAINT uq_medical_records_appointment UNIQUE (appointment_id)
);
CREATE INDEX ix_medical_records_patient ON medical_records (patient_id, created_at DESC);
CREATE INDEX ix_medical_records_doctor ON medical_records (doctor_id);

-- -------------------------------------------------------------------------------------
-- Notificaciones
-- -------------------------------------------------------------------------------------
CREATE TABLE notifications (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id        BIGINT        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    appointment_id BIGINT REFERENCES appointments (id) ON DELETE SET NULL,
    type           VARCHAR(40)   NOT NULL,
    title          VARCHAR(150)  NOT NULL,
    body           VARCHAR(1000) NOT NULL,
    status         VARCHAR(15)   NOT NULL DEFAULT 'SCHEDULED',
    scheduled_at   TIMESTAMPTZ   NOT NULL DEFAULT now(),
    sent_at        TIMESTAMPTZ,
    read_at        TIMESTAMPTZ,
    attempts       SMALLINT      NOT NULL DEFAULT 0,
    last_error     VARCHAR(500),
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_notifications_type CHECK (type IN (
        'APPOINTMENT_CREATED', 'APPOINTMENT_CONFIRMED', 'APPOINTMENT_CANCELLED',
        'APPOINTMENT_RESCHEDULED', 'APPOINTMENT_REMINDER', 'ADMIN_MESSAGE')),
    CONSTRAINT ck_notifications_status CHECK (status IN ('SCHEDULED', 'SENT', 'FAILED', 'SKIPPED')),
    CONSTRAINT ck_notifications_attempts CHECK (attempts >= 0)
);
-- Cola de envío: solo las pendientes, ordenadas por fecha programada
CREATE INDEX ix_notifications_due ON notifications (scheduled_at) WHERE status = 'SCHEDULED';
CREATE INDEX ix_notifications_user ON notifications (user_id, created_at DESC);
CREATE INDEX ix_notifications_appointment ON notifications (appointment_id);

CREATE TABLE device_tokens (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      BIGINT       NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    fcm_token    VARCHAR(512) NOT NULL,
    platform     VARCHAR(10)  NOT NULL,
    last_seen_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT uq_device_tokens_token UNIQUE (fcm_token),
    CONSTRAINT ck_device_tokens_platform CHECK (platform IN ('ANDROID', 'IOS'))
);
CREATE INDEX ix_device_tokens_user ON device_tokens (user_id);

CREATE TABLE notification_preferences (
    user_id               BIGINT      PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    appointment_reminders BOOLEAN     NOT NULL DEFAULT TRUE,
    appointment_updates   BOOLEAN     NOT NULL DEFAULT TRUE,
    admin_messages        BOOLEAN     NOT NULL DEFAULT TRUE,
    push_enabled          BOOLEAN     NOT NULL DEFAULT TRUE,
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- -------------------------------------------------------------------------------------
-- Auditoría (solo inserción; nunca se guardan contraseñas ni contenido clínico en details)
-- -------------------------------------------------------------------------------------
CREATE TABLE audit_logs (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id     BIGINT REFERENCES users (id) ON DELETE SET NULL,
    action      VARCHAR(60)  NOT NULL,
    entity_type VARCHAR(60),
    entity_id   BIGINT,
    ip_address  VARCHAR(45),
    user_agent  VARCHAR(255),
    details     JSONB,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_logs_entity ON audit_logs (entity_type, entity_id);
CREATE INDEX ix_audit_logs_user ON audit_logs (user_id, created_at DESC);
CREATE INDEX ix_audit_logs_created ON audit_logs (created_at DESC);
