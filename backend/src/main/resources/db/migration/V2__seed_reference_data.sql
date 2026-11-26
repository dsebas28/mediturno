-- =====================================================================================
-- MediTurno · V2 · Datos de referencia (necesarios en TODOS los ambientes)
-- No contiene usuarios: el primer administrador se crea de forma controlada (ver docs).
-- =====================================================================================

INSERT INTO roles (name) VALUES
    ('ROLE_PATIENT'),
    ('ROLE_DOCTOR'),
    ('ROLE_ADMIN');

INSERT INTO specialties (name, description, icon) VALUES
    ('Medicina General', 'Atención primaria, valoración integral y remisión a especialistas.', 'stethoscope'),
    ('Pediatría',        'Atención médica de niños, niñas y adolescentes.',                     'child'),
    ('Ginecología',      'Salud del sistema reproductor femenino y control prenatal.',          'female'),
    ('Cardiología',      'Diagnóstico y tratamiento de enfermedades del corazón.',              'heart'),
    ('Dermatología',     'Enfermedades de la piel, el cabello y las uñas.',                     'skin'),
    ('Oftalmología',     'Salud visual y enfermedades de los ojos.',                            'eye'),
    ('Ortopedia',        'Lesiones y enfermedades del sistema musculoesquelético.',             'bone'),
    ('Neurología',       'Trastornos del sistema nervioso.',                                    'brain'),
    ('Psicología',       'Salud mental y bienestar emocional.',                                 'psychology'),
    ('Odontología',      'Salud oral y dental.',                                                'tooth');
