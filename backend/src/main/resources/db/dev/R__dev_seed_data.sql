-- =====================================================================================
-- MediTurno · Datos FICTICIOS solo para desarrollo (perfil dev).
-- Se carga desde classpath:db/dev, que NO está incluido en los perfiles test ni prod.
-- Contraseña de todos los usuarios de ejemplo: MediTurno2026*   (solo local)
-- Migración repetible e idempotente: puede re-ejecutarse sin duplicar datos.
-- =====================================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------- Usuarios ----------
INSERT INTO users (email, password_hash, consent_accepted_at, consent_version)
SELECT u.email, crypt('MediTurno2026*', gen_salt('bf', 10)), now(), '1.0'
FROM (VALUES
    ('admin@mediturno.dev'),
    ('laura.gomez@mediturno.dev'),
    ('andres.rojas@mediturno.dev'),
    ('camila.herrera@mediturno.dev'),
    ('paciente1@mediturno.dev'),
    ('paciente2@mediturno.dev'),
    ('paciente3@mediturno.dev')
) AS u(email)
ON CONFLICT ((lower(email))) DO NOTHING;

-- ---------- Roles ----------
INSERT INTO user_roles (user_id, role_id)
SELECT u.id, r.id
FROM users u
JOIN (VALUES
    ('admin@mediturno.dev',          'ROLE_ADMIN'),
    ('laura.gomez@mediturno.dev',    'ROLE_DOCTOR'),
    ('andres.rojas@mediturno.dev',   'ROLE_DOCTOR'),
    ('camila.herrera@mediturno.dev', 'ROLE_DOCTOR'),
    ('paciente1@mediturno.dev',      'ROLE_PATIENT'),
    ('paciente2@mediturno.dev',      'ROLE_PATIENT'),
    ('paciente3@mediturno.dev',      'ROLE_PATIENT')
) AS m(email, role) ON lower(u.email) = m.email
JOIN roles r ON r.name = m.role
ON CONFLICT DO NOTHING;

-- ---------- Médicos ----------
INSERT INTO doctors (user_id, first_name, last_name, license_number, bio, phone, consultation_minutes)
SELECT u.id, d.first_name, d.last_name, d.license, d.bio, d.phone, d.minutes
FROM (VALUES
    ('laura.gomez@mediturno.dev',    'Laura',  'Gómez',   'RM-DEV-0001',
     'Médica general con enfoque en prevención y promoción de la salud.', '3000000001', 20),
    ('andres.rojas@mediturno.dev',   'Andrés', 'Rojas',   'RM-DEV-0002',
     'Cardiólogo dedicado al control de hipertensión y riesgo cardiovascular.', '3000000002', 30),
    ('camila.herrera@mediturno.dev', 'Camila', 'Herrera', 'RM-DEV-0003',
     'Pediatra con experiencia en control de crecimiento y desarrollo.', '3000000003', 30)
) AS d(email, first_name, last_name, license, bio, phone, minutes)
JOIN users u ON lower(u.email) = d.email
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO doctor_specialties (doctor_id, specialty_id)
SELECT doc.id, s.id
FROM (VALUES
    ('RM-DEV-0001', 'Medicina General'),
    ('RM-DEV-0002', 'Cardiología'),
    ('RM-DEV-0002', 'Medicina General'),
    ('RM-DEV-0003', 'Pediatría')
) AS m(license, specialty)
JOIN doctors doc ON doc.license_number = m.license
JOIN specialties s ON s.name = m.specialty
ON CONFLICT DO NOTHING;

-- ---------- Horarios: lunes a viernes 08:00-12:00 y 14:00-17:00 ----------
INSERT INTO schedules (doctor_id, day_of_week, start_time, end_time, slot_minutes, valid_from)
SELECT doc.id, dow, b.start_time, b.end_time, doc.consultation_minutes, DATE '2026-01-01'
FROM doctors doc
CROSS JOIN generate_series(1, 5) AS dow
CROSS JOIN (VALUES (TIME '08:00', TIME '12:00'), (TIME '14:00', TIME '17:00')) AS b(start_time, end_time)
WHERE doc.license_number LIKE 'RM-DEV-%'
ON CONFLICT DO NOTHING;

-- ---------- Pacientes ----------
INSERT INTO patients (user_id, first_name, last_name, document_type, document_number, birth_date, phone, gender, eps)
SELECT u.id, p.first_name, p.last_name, 'CC', p.doc, p.birth::DATE, p.phone, p.gender, 'EPS Ficticia'
FROM (VALUES
    ('paciente1@mediturno.dev', 'Sofía',  'Martínez', '1000000001', '1994-03-12', '3100000001', 'FEMALE'),
    ('paciente2@mediturno.dev', 'Mateo',  'Castro',   '1000000002', '1988-07-25', '3100000002', 'MALE'),
    ('paciente3@mediturno.dev', 'Valeria','Ruiz',     '1000000003', '2001-11-05', '3100000003', 'FEMALE')
) AS p(email, first_name, last_name, doc, birth, phone, gender)
JOIN users u ON lower(u.email) = p.email
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO notification_preferences (user_id)
SELECT id FROM users WHERE email LIKE '%@mediturno.dev'
ON CONFLICT DO NOTHING;
