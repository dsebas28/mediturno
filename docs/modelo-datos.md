# MediTurno — Modelo de datos

La fuente de verdad son las migraciones Flyway en `backend/src/main/resources/db/migration`.
Este documento explica el *porqué* de cada decisión.

## Migraciones

| Archivo | Contenido | Ambientes |
|---------|-----------|-----------|
| `V1__init_schema.sql` | 17 tablas, restricciones, índices, función `minute_of_day` | todos |
| `V2__seed_reference_data.sql` | 3 roles y 10 especialidades | todos |
| `V3__performance_indexes.sql` | Índice `ix_appointments_start` (búsquedas por fecha) | todos |
| `db/dev/R__dev_seed_data.sql` | Usuarios, médicos, pacientes y horarios **ficticios** | solo `dev` |

Regla: una migración versionada ya aplicada **nunca se edita**; los cambios van en una nueva `V<n>__descripcion.sql`.

## Diagrama entidad-relación

```
roles ──< user_roles >── users ──┬── 1:1 ── patients ──< appointments >── doctors ── 1:1 ──┐
                                 │                          │    │            │              │
                                 ├──< refresh_tokens        │    │            ├──< schedules  │
                                 ├──< password_reset_tokens │    │            ├──< availability
                                 ├──< device_tokens         │    │            └──< doctor_specialties >── specialties
                                 ├── 1:1 notification_preferences │                                         │
                                 ├──< notifications >───────┘    └── specialties ───────────────────────────┘
                                 └──< audit_logs           appointments ── 1:0..1 ── medical_records
```

## Garantías de integridad

### Sin reservas duplicadas
`appointments` tiene dos restricciones `EXCLUDE USING gist` (requieren `btree_gist`):

```sql
EXCLUDE USING gist (doctor_id WITH =,  tstzrange(start_at, end_at, '[)') WITH &&) WHERE (status IN ('PENDING','CONFIRMED'))
EXCLUDE USING gist (patient_id WITH =, tstzrange(start_at, end_at, '[)') WITH &&) WHERE (status IN ('PENDING','CONFIRMED'))
```

- A diferencia de un `UNIQUE (doctor_id, start_at)`, también bloquean solapamientos **parciales** (9:00–9:30 vs 9:15–9:45).
- El rango `[)` permite que dos citas sean contiguas (9:00–9:30 y 9:30–10:00).
- Las citas `CANCELLED`, `COMPLETED` y `NO_SHOW` no ocupan el horario.
- La base de datos rechaza el conflicto con SQLSTATE `23P01`, aunque dos transacciones lleguen al mismo tiempo. En la capa de servicio se traduce a HTTP 409.

### Horarios sin solapamiento
`schedules` rechaza franjas activas del mismo médico y el mismo día que se solapen a la vez en hora y en periodo de vigencia (`int4range` de minutos × `daterange`).
La función `minute_of_day(time)` es `IMMUTABLE` para poder usarse dentro de la restricción.

### Otras restricciones
- Email único sin distinguir mayúsculas (`UNIQUE INDEX ON lower(email)`).
- Documento único por tipo (`CC`, `CE`, `TI`, `RC`, `PA`, `PPT`).
- Estados y tipos validados con `CHECK`. Una cita `CANCELLED` exige `cancelled_at`.
- Una disponibilidad `BLOCKED` sin horas bloquea el día completo. Una `EXTRA` exige horas y duración de turno.

## Zonas horarias
- `TIMESTAMPTZ` guarda instantes en UTC: `start_at`, `end_at` y los campos de auditoría.
- `schedules` y `availability` usan `TIME`/`DATE` porque son reglas **locales** del consultorio.
  El backend las interpreta en `app.timezone` (`America/Bogota`).

## Privacidad (Ley 1581 de 2012)
- `users.consent_accepted_at` + `consent_version`: autorización expresa para el tratamiento de datos.
- `users.deleted_at`: supresión lógica (anonimización) para no romper el historial médico.
- `medical_records`: solo acceden el paciente dueño y el médico tratante. El ADMIN no ve el contenido clínico.
- `refresh_tokens.token_hash` / `password_reset_tokens.token_hash`: solo se guarda el SHA-256, nunca el token.
- `audit_logs.details` nunca guarda contraseñas ni contenido clínico.

## Datos de desarrollo
Usuarios ficticios (dominio `@mediturno.dev`). Contraseña de todos: `MediTurno2026*`. **Solo local.**

| Email | Rol |
|-------|-----|
| admin@mediturno.dev | ADMIN |
| laura.gomez@mediturno.dev | DOCTOR (Medicina General) |
| andres.rojas@mediturno.dev | DOCTOR (Cardiología, Medicina General) |
| camila.herrera@mediturno.dev | DOCTOR (Pediatría) |
| paciente1..3@mediturno.dev | PATIENT |
