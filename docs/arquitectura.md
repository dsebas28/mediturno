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
| 6. Autenticación y autorización | ✅ Completada (JWT + refresh rotativo, bloqueo, recuperación, sesiones) |
| 7. Pacientes y médicos | ✅ Completada (perfiles, buscador, especialidades, horarios y bloqueos) |
| 8. Citas y calendario | ✅ Completada (reserva anti doble reserva con prueba de concurrencia, estados, agenda) |
| 9. Notificaciones | ✅ Completada (centro de notificaciones, recordatorios, preferencias, push FCM opcional) |
| 10. Panel administrativo | ✅ Completada (indicadores y gestión de usuarios, médicos, pacientes, especialidades y citas) + rediseño visual |
| 11. Pruebas completas | ⏳ Siguiente |
| 12. Docker, despliegue y documentación final | Pendiente |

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

## 8. Autenticación y autorización (Fase 6)

### Endpoints

| Método | Ruta | Acceso | Descripción |
|--------|------|--------|-------------|
| POST | `/api/v1/auth/register` | público | Registro de paciente (exige `acceptPrivacyPolicy=true`) → 201 + tokens |
| POST | `/api/v1/auth/login` | público | Credenciales → tokens. 401 `INVALID_CREDENTIALS`, 403 `ACCOUNT_LOCKED` |
| POST | `/api/v1/auth/refresh` | público | Rota el refresh token. 401 `INVALID_TOKEN` |
| POST | `/api/v1/auth/logout` | público | Revoca la sesión del refresh token (idempotente) → 204 |
| POST | `/api/v1/auth/forgot-password` | público | Envía un código por correo → **siempre** 202 |
| POST | `/api/v1/auth/reset-password` | público | Código + nueva contraseña → 204. 400 `INVALID_RESET_CODE` |
| GET | `/api/v1/auth/me` | autenticado | Identidad, roles y versión de consentimiento |
| GET | `/api/v1/auth/sessions` | autenticado | Sesiones activas (dispositivo, IP, última actividad) |
| DELETE | `/api/v1/auth/sessions/{id}` | autenticado | Cierra una sesión propia (404 si es ajena) |
| * | `/api/v1/admin/**` | `ROLE_ADMIN` | Protegido por URL (además de `@PreAuthorize` en cada servicio) |

### Decisiones de seguridad
- **Access token**: JWT HS256 de 15 min con `sub`, `email`, `roles`, `iss`, `jti`. Sin datos personales ni clínicos.
  El secreto (`JWT_SECRET`, ≥ 256 bits) llega por entorno; si es corto, el arranque falla.
- **Refresh token**: 256 bits aleatorios, opaco, de un solo uso, 7 días. En BD solo su SHA-256.
  Todos los tokens de una sesión comparten `family_id`; **presentar uno ya usado revoca la familia completa**
  (detección de robo). La fila se bloquea con `SELECT … FOR UPDATE` para serializar refresh simultáneos.
- **Contraseñas**: BCrypt costo 12; política 8–72 caracteres con mayúscula, minúscula y número (igual en app y API).
- **Enumeración de cuentas**: mismo mensaje y mismo costo de cómputo (hash ficticio) para correo inexistente y
  contraseña incorrecta; `forgot-password` siempre responde 202 y el correo se envía de forma asíncrona.
- **Fuerza bruta**: bloqueo de 15 min tras 5 intentos fallidos + rate limit por IP (10/min) en los endpoints públicos,
  con 429 y `Retry-After`. El contador vive en memoria (una instancia); con varias, usar Redis.
- **Fallos que deben persistir**: `login` y `refresh` usan `@Transactional(noRollbackFor = ApiException.class)` para
  que el contador de intentos y la revocación por reutilización se guarden aunque la respuesta sea un error.
- **Recuperación**: código Crockford Base32 `XXXXX-XXXXX` (50 bits), 30 min, un solo uso; pedir uno nuevo invalida
  el anterior; restablecer cierra todas las sesiones.
- **Primer administrador**: `BOOTSTRAP_ADMIN_EMAIL` + `BOOTSTRAP_ADMIN_PASSWORD` al arrancar, solo si no existe
  ningún ADMIN. Ninguna migración contiene credenciales.
- **Auditoría**: registro, login exitoso/fallido/bloqueado, bloqueo de cuenta, reutilización de refresh, logout,
  cierre de sesión y recuperación de contraseña (sin contraseñas, tokens ni códigos).

### App móvil
- Pantallas reales de **login**, **registro** (con autorización de datos y enlace a la política) y
  **recuperación en dos pasos**; política de tratamiento de datos en `/privacy`.
- `AuthController` conecta el repositorio con la sesión: al iniciar sesión, el router lleva al área del rol.
- **Logout**: revoca en el servidor si hay red y **siempre** limpia la sesión local.
- Los errores por campo del backend (`errors[]`) se muestran bajo el campo correspondiente.

## 9. Pacientes, médicos y especialidades (Fase 7)

### Endpoints

| Método | Ruta | Rol | Descripción |
|--------|------|-----|-------------|
| GET | `/api/v1/specialties` | autenticado | Especialidades activas con número de médicos activos (una sola consulta) |
| GET | `/api/v1/doctors?specialtyId=&q=&page=&size=` | autenticado | Buscador paginado (máx. 50 por página); `q` busca en nombre y apellido |
| GET | `/api/v1/doctors/{id}` | autenticado | Perfil público + horario semanal vigente. **Sin teléfono ni correo** |
| GET/PUT | `/api/v1/doctors/me` | DOCTOR | Perfil profesional propio (bio, teléfono, duración de consulta) |
| GET/POST | `/api/v1/doctors/me/schedules` | DOCTOR | Franjas semanales. 409 si se solapan |
| PUT/DELETE | `/api/v1/doctors/me/schedules/{id}` | DOCTOR | 404 si la franja es de otro médico |
| GET/POST | `/api/v1/doctors/me/availability` | DOCTOR | Bloqueos (día completo o por horas) y franjas extra |
| DELETE | `/api/v1/doctors/me/availability/{id}` | DOCTOR | 404 si es de otro médico |
| GET/PUT | `/api/v1/patients/me` | PATIENT | Perfil personal; el documento de identidad no es editable |

### Decisiones
- **Búsqueda dinámica** con `Specification` (JPA Criteria): filtros opcionales sin concatenar SQL; los comodines
  `%` y `_` del texto del usuario se escapan.
- **N+1 evitado** con `@BatchSize` en las especialidades del médico: una página de 20 médicos = 2 consultas.
  (Un `JOIN FETCH` con paginación obligaría a Hibernate a paginar en memoria.)
- **MapStruct** genera los mappers en compilación con `unmappedTargetPolicy=ERROR`: si un DTO gana un campo
  sin origen, la compilación falla.
- **Propiedad del recurso**: todo `/me/...` resuelve el médico o paciente desde el JWT; un id ajeno responde 404.
- **Solapamiento de franjas**: lo garantiza `ex_schedules_overlap` en la BD; se usa `saveAndFlush` para que el 409
  salga dentro del servicio y no al confirmar la transacción.
- **Nombre de la restricción violada**: se lee del campo estructurado del driver de PostgreSQL
  (`ServerErrorMessage.getConstraint()`), porque Hibernate no lo extrae en violaciones de exclusión (23P01).
- **Zona horaria**: `hibernate.type.java_time_use_direct_jdbc=true`. Sin esto, `hibernate.jdbc.time_zone=UTC` también
  desplazaba los `LocalTime` según la zona de la JVM (08:00 se guardaba como 13:00 en Bogotá). Hay una prueba que
  verifica el valor almacenado.

### App móvil
- **Paciente**: dashboard (saludo, buscador, próxima cita*, accesos rápidos, especialidades populares, médicos
  destacados), catálogo de especialidades, buscador con espera de 400 ms y paginación infinita, perfil del médico
  con horario semanal, perfil personal editable y sesiones activas.
- **Médico**: inicio con su horario, perfil profesional editable, franjas semanales (crear/editar/eliminar) y
  bloqueos/franjas extra.
- **Administrador**: perfil y sesiones (el panel se describe en la sección 12).
- \* La tarjeta de próxima cita y el botón "Reservar cita" quedan visibles pero inactivos hasta la Fase 8.

## 10. Citas y calendario (Fase 8)

### Endpoints

| Método | Ruta | Rol | Descripción |
|--------|------|-----|-------------|
| GET | `/api/v1/doctors/{id}/availability?from=&to=` | autenticado | Turnos libres por día (máx. 31 días, horizonte 60 días) |
| POST | `/api/v1/appointments` | PATIENT | Reservar. 409 `SLOT_UNAVAILABLE` si el turno ya no está libre |
| GET | `/api/v1/appointments/my?scope=upcoming\|history` | PATIENT | Próximas o historial (paginado) |
| GET | `/api/v1/appointments/{id}` | participante / ADMIN | Detalle con `actions` permitidas para quien consulta |
| PATCH | `/api/v1/appointments/{id}/cancel` | participante / ADMIN | Paciente: hasta 2 h antes |
| PATCH | `/api/v1/appointments/{id}/reschedule` | PATIENT | Cancela + reserva en una sola transacción |
| PATCH | `/api/v1/appointments/{id}/confirm` | DOCTOR de la cita | PENDING → CONFIRMED |
| PATCH | `/api/v1/appointments/{id}/complete` | DOCTOR de la cita | → COMPLETED (+ historia clínica opcional) |
| PATCH | `/api/v1/appointments/{id}/no-show` | DOCTOR de la cita | → NO_SHOW |
| GET | `/api/v1/appointments/{id}/medical-record` | paciente / médico tratante | **ADMIN recibe 403**; cada lectura se audita |
| GET | `/api/v1/doctors/me/appointments?from=&to=` | DOCTOR | Agenda (día / semana / mes) |
| GET | `/api/v1/doctors/me/patients` | DOCTOR | Pacientes con citas no canceladas |

### Cálculo de disponibilidad (`SlotCalculator`)
Función pura (sin BD ni reloj): `franjas semanales vigentes + franjas extra − bloqueos − citas activas − turnos antes de
ahora + 1 h`. Las reglas están en hora local del consultorio (`America/Bogota`) y el resultado son instantes. 9 pruebas
unitarias cubren cada regla.

### Anti doble reserva (tres capas)
1. **Bloqueo pesimista** de la fila del médico (`SELECT … FOR UPDATE`) durante la reserva: las reservas concurrentes con
   el mismo médico se procesan en serie.
2. Con el bloqueo tomado se **recalculan** los turnos y el pedido debe estar entre ellos (también descarta horas que no
   coinciden con un turno, p. ej. 10:10).
3. Restricciones **`EXCLUDE`** de PostgreSQL por médico y por paciente → 409 con mensaje específico.

**Prueba de concurrencia** (`AppointmentsIT`): 10 pacientes reservan el mismo turno al mismo tiempo → exactamente un 201,
nueve 409 y una sola cita activa en la BD.

### Máquina de estados
Las transiciones viven en la entidad `Appointment` (`confirm`, `cancel`, `complete`, `markNoShow`); una transición
inválida responde 422 `INVALID_STATE_TRANSITION`. `AppointmentAccess` decide quién ve la cita (los demás reciben 404) y
qué acciones puede hacer; el servidor devuelve `actions` para que la app no duplique reglas.

### Reprogramación atómica
Con el médico bloqueado: cancelar la original → recalcular → reservar la nueva (`rescheduled_from_id`). Si el nuevo
turno está ocupado, la transacción completa se revierte y la cita original queda intacta (probado).

### Eventos
Cada cambio publica `AppointmentEvent` (CREATED, CONFIRMED, CANCELLED, RESCHEDULED, COMPLETED, NO_SHOW). En la Fase 9
el módulo de notificaciones los escuchará tras confirmar la transacción.

### App móvil
- **Reserva**: calendario mensual (`table_calendar`) que solo habilita días con turnos → turnos agrupados en mañana /
  tarde / noche → confirmación con motivo opcional → pantalla de éxito. Si el turno se ocupa mientras se confirma, se
  informa y se ofrece elegir otro.
- **Mis citas**: próximas e historial; detalle con acciones según `actions`; cancelación con motivo; reprogramación con
  el mismo calendario; registro de atención visible si existe.
- **Médico**: agenda semanal/mensual, detalle con datos del paciente, confirmar, registrar atención (historia clínica
  opcional, diagnóstico obligatorio si hay datos clínicos), marcar inasistencia; lista de pacientes.
- **Hora del consultorio**: las fechas viajan como ISO con desfase (`-05:00`) y se muestran sin convertir a la zona del
  teléfono (`ClinicTime`).
- **Compatibilidad**: `table_calendar` usa la biblioteca Material antigua (obsoleta desde Flutter 3.47);
  `LegacyMaterialBridge` le da el ancestro `Material` que necesita. Se elimina cuando el paquete migre.

## 11. Notificaciones (Fase 9)

Guía para activar el push: [notificaciones-firebase.md](notificaciones-firebase.md).

### Endpoints

| Método | Ruta | Rol | Descripción |
|--------|------|-----|-------------|
| GET | `/api/v1/notifications` | autenticado | Centro de notificaciones (solo las ya vencidas) |
| GET | `/api/v1/notifications/unread-count` | autenticado | Badge de no leídas |
| PATCH | `/api/v1/notifications/{id}/read` · `/read-all` | autenticado | Marcar leídas (404 si es de otro usuario) |
| GET/PUT | `/api/v1/notifications/preferences` | autenticado | Recordatorios, cambios, avisos y push; `pushAvailable` |
| POST/DELETE | `/api/v1/notifications/devices` | autenticado | Registrar / dar de baja el token FCM |
| POST | `/api/v1/admin/notifications` | ADMIN | Aviso a pacientes, médicos o ambos |

### Diseño
- **Eventos → filas → despacho**: `AppointmentEvent` (publicado por el servicio de citas) se escucha con
  `@TransactionalEventListener(AFTER_COMMIT)`; `AppointmentNotifier` crea las filas en una transacción propia y los
  recordatorios quedan programados (`scheduled_at`). Un fallo al notificar nunca afecta a la cita.
- **Despachador** (`@Scheduled` cada 30 s): toma lo vencido con `FOR UPDATE SKIP LOCKED`, descarta recordatorios de
  citas que ya no están activas, aplica preferencias, envía el push y marca `SENT`. Reintentos con espera creciente
  y estado `FAILED` tras 3 intentos (la notificación sigue visible en la app).
- **`PushGateway`**: `FcmPushGateway` si existe `FIREBASE_CREDENTIALS_FILE`, `LoggingPushGateway` si no. El dominio no
  depende de Firebase y todo se prueba con un `PushGateway` simulado.
- `firebase-admin` se incluye **sin** Cloud Storage ni Firestore: Storage arrastraba `jackson-dataformat-xml`, que hacía
  que la API pudiera responder en XML (lo detectaron las pruebas del manejador de errores).

### App móvil
- Pestaña **Avisos** (paciente) con badge; campana con badge en el inicio del médico; preferencias desde el perfil.
- `PushService` con implementación vacía por defecto y `FirebasePushService` si `--dart-define=FIREBASE_ENABLED=true`.
  `PushCoordinator` registra el dispositivo al iniciar sesión, lo da de baja **antes** de cerrar sesión, muestra los
  push recibidos con la app abierta y abre la cita al tocar uno.
- Android aplica el plugin de Google Services **solo si existe** `google-services.json`: el proyecto compila sin Firebase.

## 12. Panel administrativo (Fase 10)

Todo vive bajo `/api/v1/admin/**`: la regla por URL exige ADMIN y, además, `AdminController` lleva
`@PreAuthorize("hasRole('ADMIN')")` (defensa en profundidad). Cada cambio queda en `audit_logs`.

### Endpoints

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | `/api/v1/admin/dashboard` | Totales, citas de hoy, citas por estado, últimos 6 meses y 5 especialidades más solicitadas |
| GET | `/api/v1/admin/users?q=&role=` | Cuentas (búsqueda por correo y rol) con el nombre de su perfil |
| PATCH | `/api/v1/admin/users/{id}/status` | Activar / desactivar (desactivar revoca sus refresh tokens) |
| PATCH | `/api/v1/admin/users/{id}/unlock` | Levantar el bloqueo por intentos fallidos |
| PUT | `/api/v1/admin/users/{id}/roles` | Reemplazar roles (cierra sus sesiones) |
| GET/POST | `/api/v1/admin/doctors` | Médicos activos e inactivos · crear cuenta + perfil profesional |
| GET/PUT | `/api/v1/admin/doctors/{id}` | Detalle · editar (datos, especialidades, activación) |
| GET/POST | `/api/v1/admin/patients` | Pacientes (nombre, documento o correo) · alta asistida |
| GET/PUT | `/api/v1/admin/patients/{id}` | Detalle · editar (incluye corrección de documento y activación) |
| GET/POST | `/api/v1/admin/specialties` | Catálogo completo con número de médicos · crear |
| PUT | `/api/v1/admin/specialties/{id}` | Editar / activar / desactivar |
| GET | `/api/v1/admin/appointments?status=&doctorId=&from=&to=&q=` | Citas con filtros (fechas en hora local) |

### Reglas
- **Nada se borra**: médicos, pacientes y especialidades tienen historial; "eliminar" es desactivar.
- Un administrador **no puede desactivarse** ni **quitarse su rol ADMIN** (evita quedarse sin administradores).
- Los roles PATIENT y DOCTOR **exigen su perfil**; un médico nuevo se crea desde la gestión de médicos.
- Registro médico, documento, correo y nombre de especialidad son únicos (sin importar mayúsculas) → 409.
- El alta asistida de pacientes exige `consentObtained = true` y guarda la versión de la autorización (Ley 1581).
- **El administrador no ve historias clínicas**: el detalle de la cita indica que existe un registro, pero el endpoint
  responde 403 y la app no ofrece el botón.
- El dashboard agrega en PostgreSQL (`generate_series` para que los meses sin citas salgan en cero) en vez de cargar
  entidades.

### App móvil
- **Panel**: cabecera de marca con citas de hoy, pacientes y médicos; accesos a la gestión; barras mensuales
  (`fl_chart`, una sola serie con detalle al tocar), proporción por estado (color + nombre + número) y ranking de
  especialidades.
- **Usuarios**: búsqueda con espera de 400 ms, filtro por rol y hoja de acciones (roles, desbloquear, activar).
- **Médicos / Pacientes / Especialidades**: listados con estado visible y formularios de creación y edición.
- **Citas**: filtros por estado, fechas y paciente; el detalle reutiliza la pantalla de cita con
  `AppointmentViewer.admin` (solo puede cancelar, según las acciones que calcula el servidor).
- **Enviar aviso**: público (todos, pacientes, médicos), confirmación previa y advertencia de no incluir datos de salud.

### Identidad visual
- Paleta tomada del logo (azul del calendario, azul marino de "Medi", turquesa de "Turno"), tipografía **Poppins**
  (incluida en la app, licencia OFL) y cabeceras con degradado de marca y borde curvo.
- **Logo animado** en el splash (`AnimatedBrandLogo`): entrada elástica del emblema, ondas de pulso, brillo diagonal,
  letras que aparecen una a una y trazo del subrayado.
- Íconos de lanzador generados desde el emblema con `flutter_launcher_icons`.

## 13. Interfaz y rendimiento (mejora integral)

Mediciones antes y después, causas y recomendaciones: [rendimiento.md](rendimiento.md).

- **Acceso**: tema oscuro propio (`AppTheme.auth`) con hélice de ADN animada por código (`DnaHelix`), el lema
  "Tu salud, a tiempo." con degradado lima → turquesa → cian y el formulario en una tarjeta translúcida. Con ancho
  ≥ 900 px se muestra en dos columnas. Los widgets de formulario son los mismos: la lógica no cambió.
- **Navegación adaptable**: barra flotante inferior en celulares; **menú lateral** (`NavigationRail`) desde 840 px,
  que muestra los nombres de las secciones desde 1200 px.
- **Listados paginados** (`PagedListView`): desplazamiento infinito. El pie de la lista pide la página siguiente
  cuando está por aparecer, así que también funciona si la primera página no llena la pantalla.
- **Esqueletos de carga** con brillo (`SkeletonList`) y transición suave entre carga, datos y error (`AsyncValueView`).
- **Movimiento reducido**: las animaciones en bucle se detienen si el sistema lo pide (las pruebas usan esa ruta).
