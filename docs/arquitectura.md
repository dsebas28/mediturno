# MediTurno — Arquitectura

> Documento vivo. Refleja las decisiones aprobadas en la Fase 1 y se actualiza al cerrar cada fase.

## 1. Visión general

```
┌──────────────────────────────┐        HTTPS/JSON         ┌───────────────────────────────────┐
│  App Flutter (Android / iOS) │ ────────────────────────► │  API REST Spring Boot (Java 21)   │
│  Paciente · Médico · Admin   │ ◄──────────────────────── │  /api/v1/**  (JWT stateless)      │
│  Riverpod · GoRouter · Dio   │   Access + Refresh JWT    │  Security · JPA · Flyway · OpenAPI│
└──────────────┬───────────────┘                           └───────┬───────────────┬───────────┘
               │ token FCM del dispositivo                         │ JDBC          │ Firebase Admin SDK
               ▼                                                   ▼               ▼
      ┌──────────────────┐                               ┌──────────────┐   ┌───────────────────┐
      │ Firebase Cloud   │ ◄──────── envío push ──────── │ PostgreSQL 16│   │ SMTP (Mailpit en  │
      │ Messaging        │                               │  (Docker)    │   │ dev)              │
      └──────────────────┘                               └──────────────┘   └───────────────────┘
```

## 2. Decisiones técnicas

| # | Decisión | Motivo |
|---|----------|--------|
| D1 | Monorepo (`backend/`, `mobile/`, `docs/`) | Versionado conjunto y presentación unificada |
| D2 | Backend como monolito modular por dominio | Cohesión por funcionalidad; extraíble a servicios si crece |
| D3 | Una sola app móvil para los 3 roles, con `ShellRoute` por rol | Menos mantenimiento; el backend es quien autoriza |
| D4 | Access JWT (15 min) + refresh token opaco (7 días), hasheado en BD y rotado | Logout real, revocación y control de sesiones |
| D5 | Horarios libres calculados: `schedules` − `availability` (bloqueos) − citas activas | Sin millones de filas de slots; reglas flexibles |
| D6 | Anti doble reserva: restricción `EXCLUDE USING gist` + transacción con `SELECT … FOR UPDATE` → HTTP 409 | La BD garantiza la integridad aunque falle la aplicación |
| D7 | Reprogramar = cancelar + crear en una sola transacción (`rescheduled_from_id`) | Atomicidad y trazabilidad |
| D8 | Fechas `timestamptz` en UTC; presentación en `America/Bogota` | Sin ambigüedad de zona horaria |
| D9 | La cita nace `PENDING` y el médico la confirma | Control profesional de la agenda |
| D10 | El ADMIN **no** accede al contenido clínico (`medical_records`), solo a metadatos | Privacidad desde el diseño, Ley 1581 de 2012 |
| D11 | Recordatorios como filas `notifications` programadas + `@Scheduled` con `FOR UPDATE SKIP LOCKED` | Funciona con varias instancias del backend |
| D12 | Errores en formato RFC 7807 (`ProblemDetail`) | Contrato de errores estándar para la app |

## 3. Roles

- `ROLE_PATIENT`: reserva y gestiona sus propias citas; ve solo su información.
- `ROLE_DOCTOR`: gestiona su agenda, horarios y las citas que le pertenecen; registra la atención.
- `ROLE_ADMIN`: administra usuarios, médicos, especialidades y citas; consulta estadísticas.

La autorización se aplica en el backend (`@PreAuthorize` y verificación de propiedad del recurso).

## 4. Modelo de datos

Tablas: `users`, `roles`, `user_roles`, `patients`, `doctors`, `specialties`, `doctor_specialties`,
`schedules`, `availability`, `appointments`, `notifications`, `medical_records`, `audit_logs`,
y además `refresh_tokens`, `password_reset_tokens`, `device_tokens`, `notification_preferences`.

Detalle y justificación en [modelo-datos.md](modelo-datos.md).

## 5. Estado de las fases

| Fase | Estado |
|------|--------|
| 1. Análisis y arquitectura | ✅ Aprobada |
| 2. Entorno de desarrollo | ✅ Completada |
| 3. Base de datos y migraciones | ✅ Completada (15 pruebas de esquema) |
| 4. Núcleo del backend | ✅ Completada (errores RFC 7807, auditoría AOP, paginación) |
| 5. Núcleo de Flutter | ✅ Completada (tema, router por rol, red con refresh, 36 pruebas) |
| 6. Autenticación y autorización | ⏳ Siguiente |
| 7 – 12 | Pendientes |

## 6. Núcleo del backend (Fase 4)

### Formato de errores
Toda respuesta de error es `application/problem+json`:

```json
{
  "type": "https://mediturno.dev/errors/slot-unavailable",
  "title": "Conflict",
  "status": 409,
  "detail": "El horario seleccionado ya no está disponible.",
  "instance": "/api/v1/appointments",
  "code": "SLOT_UNAVAILABLE",
  "timestamp": "2026-11-25T23:00:00Z",
  "errors": [ { "field": "email", "message": "..." } ]   // solo en VALIDATION_ERROR
}
```

- `code` (enum `ErrorCode`) es el contrato estable que usa la app; `detail` es un texto en español para el usuario.
- `DatabaseConstraintMapper` convierte violaciones de restricciones de PostgreSQL (por nombre de restricción)
  en 409 específicos, p. ej. `ex_appointments_doctor_overlap` → `SLOT_UNAVAILABLE`.
- Los 401/403 de la cadena de Spring Security usan el mismo formato (`ProblemDetailSecurityHandler`).
- Los errores 500 nunca exponen mensajes internos, SQL ni trazas.

### Auditoría
- `@Audited(action, entityType, entityId)` en métodos de servicio: registra en `audit_logs` al terminar sin excepción.
  `entityId` es SpEL de solo lectura (`#result.id()`, `#id`), evaluado en un `SimpleEvaluationContext` restringido.
- `AuditService.recordIndependently(...)` usa `REQUIRES_NEW` para eventos que deben persistir aunque la operación
  falle (p. ej. intentos de login fallidos).
- Se guarda usuario, IP y User-Agent; nunca contraseñas, tokens ni contenido clínico.

## 7. Núcleo de Flutter (Fase 5)

```
lib/
├── main.dart                 carga SharedPreferences, locale es_CO y arranca ProviderScope
├── app.dart                  MaterialApp.router + tema
├── core/
│   ├── config/               AppConfig (API_BASE_URL y APP_ENV vía --dart-define)
│   ├── constants/            claves de almacenamiento, rutas de la API, timeouts
│   ├── errors/               AppException sellada: Network / SessionExpired / Api / Unexpected
│   ├── network/              dioProvider, AuthInterceptor, ApiErrorMapper
│   ├── router/               GoRouter + resolveRedirect (función pura)
│   ├── storage/              SecureTokenStorage (Keystore/Keychain) y AppPreferences
│   ├── theme/                paleta, espaciado y ThemeData Material 3
│   └── utils/                JwtDecoder
├── shared/                   PrimaryButton, AppTextField, vistas de estado, BrandLogo, RoleShell
└── features/authentication/  dominio de sesión, SessionController, Splash, Onboarding
```

### Sesión y navegación
- `SessionController` (Riverpod) es la fuente de verdad: `SessionUnknown` → `SessionUnauthenticated` | `SessionAuthenticated(user)`.
- El rol se lee de los claims del access token (`sub`, `email`, `roles`) **solo para la interfaz**; el backend autoriza siempre.
- `resolveRedirect` decide la ruta: splash mientras se restaura, onboarding la primera vez, login sin sesión y
  el área del rol (`/patient`, `/doctor`, `/admin`) con sesión. Un rol no puede abrir rutas de otro.
- Cada rol tiene un `StatefulShellRoute` con barra inferior; cada pestaña conserva su historial.

### Red
- `AuthInterceptor` (`QueuedInterceptor`) adjunta el access token y, ante un 401, renueva con el refresh token:
  - varias peticiones con 401 simultáneas → **un solo** `POST /auth/refresh`;
  - refresh rechazado (4xx) → se cierra la sesión; fallo de red → la sesión se conserva;
  - el reintento usa un Dio sin interceptor (evita bloqueo mutuo en la cola) y nunca se reintenta dos veces.
- `ApiErrorMapper` convierte el ProblemDetail del backend en `ApiException(code, message, fieldErrors)`.
- En debug solo se registran método, URL y estado: nunca cuerpos ni cabeceras.

### Seguridad de plataforma
- Tokens solo en almacenamiento cifrado; `SharedPreferences` solo guarda si el onboarding ya se vio.
- Android: HTTP sin TLS permitido **solo en debug** y solo hacia `10.0.2.2`/`localhost`; `allowBackup=false`.
- iOS: `NSAllowsLocalNetworking` (HTTP solo a direcciones locales); el resto exige HTTPS.

### Contrato pendiente con el backend (Fase 6)
- `POST /auth/login` y `POST /auth/refresh` responden `{ "accessToken", "refreshToken" }`.
- Claims del access token: `sub` (id de usuario), `email`, `roles` (lista), `exp`.
