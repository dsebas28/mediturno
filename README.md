<div align="center">

<img src="docs/assets/login-adn.gif" alt="MediTurno: Tu salud, a tiempo" width="100%">

# MediTurno

**Citas médicas sin filas ni llamadas.**
App móvil para pacientes y médicos, con panel administrativo, sobre una API REST segura.

<p>
<img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
<img alt="Dart" src="https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white">
<img alt="Java" src="https://img.shields.io/badge/Java-21-E76F00?logo=openjdk&logoColor=white">
<img alt="Spring Boot" src="https://img.shields.io/badge/Spring_Boot-3.5-6DB33F?logo=springboot&logoColor=white">
<img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white">
<img alt="Docker" src="https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white">
<img alt="Firebase" src="https://img.shields.io/badge/Firebase-Cloud_Messaging-FFCA28?logo=firebase&logoColor=black">
</p>

<p>
<img alt="Pruebas backend" src="https://img.shields.io/badge/pruebas_backend-126_✓-2ea44f">
<img alt="Pruebas app" src="https://img.shields.io/badge/pruebas_app-81_✓-2ea44f">
<img alt="Ley 1581" src="https://img.shields.io/badge/datos_personales-Ley_1581_de_2012-02A9B7">
</p>

[Qué es](#-qué-es-mediturno) · [Capturas](#-capturas) · [Funciones](#-qué-puede-hacer-cada-persona) · [Arquitectura](#-arquitectura) · [Base de datos](#-base-de-datos) · [Cómo ejecutarlo](#-cómo-ejecutarlo)

</div>

---

## 🩺 Qué es MediTurno

Pedir una cita médica en muchos consultorios todavía significa llamar, esperar en línea o hacer fila para
que alguien busque un espacio en una agenda de papel. MediTurno resuelve eso de punta a punta:

- **El paciente** encuentra al especialista, ve los horarios que de verdad están libres y reserva en segundos.
  Después recibe la confirmación y los recordatorios en el celular.
- **El médico** maneja su agenda desde la app: confirma citas, registra la atención y bloquea días de vacaciones.
- **La administración** tiene un panel con indicadores y gestiona médicos, pacientes, especialidades y cuentas.

Lo construí como un producto real, no como una maqueta. Por eso tiene autenticación seria, reglas de negocio
en el servidor, pruebas automáticas contra una base de datos de verdad y cuidado con los datos de salud,
que en Colombia son datos sensibles.

> Todos los nombres, documentos y citas que aparecen en las capturas son **ficticios**.

## 📸 Capturas

<div align="center">

<img src="docs/assets/escritorio-login.png" alt="Inicio de sesión en pantalla ancha" width="100%">

<sub>Inicio de sesión en tablet o computador: la hélice de ADN está dibujada por código y se anima en tiempo real.</sub>

<br><br>

<img src="docs/assets/app-paciente.png" alt="Pantallas del paciente" width="100%">

<sub>Recorrido del paciente: acceso, inicio, perfil del médico y reserva. En la reserva solo aparecen las horas
libres (las 9:30 de ese día ya estaba tomada).</sub>

<br><br>

<img src="docs/assets/app-medico-admin.png" alt="Pantallas del médico y del administrador" width="100%">

<sub>El médico ve su día y su agenda. El administrador tiene indicadores y gestión de cuentas.</sub>

<br><br>

<img src="docs/assets/escritorio-panel.png" alt="Panel administrativo en pantalla ancha" width="100%">

<sub>En pantallas anchas la navegación pasa a un menú lateral y el panel se reorganiza en columnas.</sub>

<br><br>

<img src="docs/assets/logo-animado.gif" alt="Logo animado de MediTurno" width="320">

<sub>Logo animado del splash: entrada elástica, ondas de pulso, brillo y el nombre escrito letra por letra.</sub>

</div>

## ✨ Qué puede hacer cada persona

<table>
<tr>
<th width="33%">👤 Paciente</th>
<th width="33%">🩺 Médico</th>
<th width="33%">🛠️ Administrador</th>
</tr>
<tr valign="top">
<td>

- Registro con autorización de datos (Ley 1581)
- Buscar médicos por nombre o especialidad
- Ver disponibilidad real por día y hora
- Reservar, reprogramar y cancelar
- Historial y registro de cada atención
- Centro de notificaciones y recordatorios
- Sesiones activas y cierre remoto

</td>
<td>

- Agenda del día, la semana o el mes
- Confirmar citas y marcar inasistencias
- Registrar la atención (motivo, diagnóstico, fórmula)
- Horario semanal por franjas
- Bloqueos por vacaciones y horas extra
- Lista de sus pacientes
- Avisos de nuevas citas y cambios

</td>
<td>

- Panel con indicadores y gráficas
- Gestión de médicos y especialidades
- Alta asistida de pacientes
- Cuentas: roles, desbloqueo, activación
- Todas las citas con filtros
- Avisos masivos a pacientes o médicos
- Todo queda en la bitácora de auditoría

</td>
</tr>
</table>

## 🧠 Lo que tiene por dentro

**Nunca dos citas en el mismo horario.** La protección contra reservas duplicadas tiene tres capas:

1. Un bloqueo pesimista sobre el médico mientras se reserva.
2. Se recalculan los espacios libres dentro de la misma transacción.
3. Una restricción `EXCLUDE` de PostgreSQL rechaza cualquier solapamiento, aunque lleguen dos peticiones al mismo milisegundo.

Hay una prueba de concurrencia que lo verifica.

**Sesiones seguras.**
- JWT de 15 minutos más un *refresh token* opaco de un solo uso, guardado como hash.
- Si alguien reutiliza un refresh token robado, se revoca toda la familia de sesiones.
- BCrypt con costo 12, bloqueo tras 5 intentos fallidos y límite de peticiones en los endpoints de acceso.

**Datos de salud protegidos.**
- La historia clínica solo la ven el paciente y su médico tratante; el administrador no tiene acceso.
- Cada lectura queda auditada.
- El consentimiento de tratamiento de datos se registra con su versión.

**Notificaciones que no se pierden.**
- Cada cambio de una cita genera un evento que se guarda en la base de datos *después* de confirmarse la transacción.
- Un despachador las envía con reintentos y crea los recordatorios de 24 h y 1 h.
- El push con Firebase es opcional: sin él, la app sigue funcionando con su centro de notificaciones.

**Rápido de verdad.** Hice un diagnóstico de rendimiento con medidas antes y después:
- Problemas N+1 corregidos (de 10 consultas a 4 en el listado de usuarios).
- Respuestas comprimidas (de 15 KB a 1,1 KB).
- Índices nuevos y listados paginados con desplazamiento infinito.
- Detalle en [docs/rendimiento.md](docs/rendimiento.md).

## 🏗️ Arquitectura

```mermaid
flowchart LR
    subgraph APP["📱 App Flutter · Android / iOS"]
        direction TB
        UI["Pantallas por rol<br/>Material 3 · GoRouter"]
        ST["Estado<br/>Riverpod"]
        NET["Red<br/>Dio + renovación de sesión"]
        SEC[("Almacenamiento<br/>cifrado")]
        UI --> ST --> NET
        NET -.tokens.- SEC
    end

    subgraph API["☕ API REST · Spring Boot 3.5 / Java 21"]
        direction TB
        F["Seguridad<br/>JWT · roles · límite de peticiones"]
        C["Controladores<br/>/api/v1/**"]
        S["Servicios<br/>reglas de negocio · auditoría"]
        R["Repositorios<br/>JPA · Hibernate"]
        EV["Eventos de citas → notificaciones"]
        F --> C --> S --> R
        S --> EV
    end

    DB[("🐘 PostgreSQL 16<br/>Flyway · EXCLUDE")]
    MAIL["✉️ SMTP<br/>recuperación de contraseña"]
    FCM["🔔 Firebase<br/>Cloud Messaging"]

    NET -- "HTTPS · JSON" --> F
    R --> DB
    EV --> DB
    S --> MAIL
    EV --> FCM
    FCM -. push .-> APP
```

Así se reserva una cita, y por qué no se puede duplicar:

```mermaid
sequenceDiagram
    autonumber
    actor P as Paciente
    participant A as App
    participant S as API
    participant D as PostgreSQL
    P->>A: Elige médico, día y hora
    A->>S: POST /api/v1/appointments
    S->>D: SELECT … FOR UPDATE (bloquea al médico)
    S->>S: Recalcula horas libres (horario − bloqueos − citas)
    S->>D: INSERT cita (PENDING)
    Note over D: EXCLUDE impide cualquier<br/>solapamiento, aun en carrera
    D-->>S: OK
    S-->>A: 201 Created
    S--)D: Evento → notificación al médico<br/>+ recordatorios 24 h y 1 h
    A-->>P: "Cita reservada"
```

## 🗄️ Base de datos

17 tablas versionadas con Flyway. Las relaciones principales:

```mermaid
erDiagram
    users ||--o{ user_roles : "tiene"
    roles ||--o{ user_roles : "se asigna"
    users ||--o| patients : "perfil de paciente"
    users ||--o| doctors : "perfil de médico"
    doctors ||--o{ doctor_specialties : "atiende"
    specialties ||--o{ doctor_specialties : "agrupa"
    doctors ||--o{ schedules : "horario semanal"
    doctors ||--o{ availability : "bloqueos y extras"
    patients ||--o{ appointments : "reserva"
    doctors ||--o{ appointments : "atiende"
    specialties ||--o{ appointments : "de"
    appointments ||--o| medical_records : "registro de atención"
    users ||--o{ notifications : "recibe"
    users ||--o{ device_tokens : "dispositivos"
    users ||--o{ refresh_tokens : "sesiones"
    users ||--o{ audit_logs : "acciones"

    users {
        bigint id PK
        varchar email UK
        varchar password_hash "BCrypt"
        boolean enabled
        timestamptz locked_until
        timestamptz consent_accepted_at "Ley 1581"
    }
    patients {
        bigint id PK
        bigint user_id FK
        varchar document_type
        varchar document_number UK
        varchar eps
    }
    doctors {
        bigint id PK
        bigint user_id FK
        varchar license_number UK
        smallint consultation_minutes
        boolean active
    }
    appointments {
        bigint id PK
        bigint patient_id FK
        bigint doctor_id FK
        bigint specialty_id FK
        timestamptz start_at
        timestamptz end_at
        varchar status "PENDING · CONFIRMED · COMPLETED · CANCELLED · NO_SHOW"
    }
    medical_records {
        bigint id PK
        bigint appointment_id FK
        text diagnosis "solo paciente y médico"
    }
    notifications {
        bigint id PK
        bigint user_id FK
        varchar type
        timestamptz scheduled_at
        varchar status
    }
```

El detalle de cada tabla, las restricciones y los datos de prueba están en [docs/modelo-datos.md](docs/modelo-datos.md).

## 🧰 Tecnologías y lenguajes

| Capa | Tecnologías |
|------|-------------|
| **App móvil** | Dart · Flutter 3.50 · Material 3 · Riverpod · GoRouter · Dio · Freezed · flutter_secure_storage · fl_chart · table_calendar · Firebase Messaging |
| **Backend** | Java 21 · Spring Boot 3.5 · Spring Security · JPA / Hibernate · Flyway · Bucket4j · springdoc-openapi (Swagger) |
| **Base de datos** | PostgreSQL 16 (restricciones `EXCLUDE` con `btree_gist`) |
| **Infraestructura** | Docker · Docker Compose · Mailpit (correo de desarrollo) |
| **Pruebas** | JUnit 5 · Mockito · Testcontainers (PostgreSQL real) · JaCoCo · flutter_test |

Lenguajes del repositorio: **Java**, **Dart**, **SQL**, y Kotlin y Swift en la parte nativa de Android e iOS.

## 🚀 Cómo ejecutarlo

**Requisitos:**
- JDK 21
- Docker Desktop
- Flutter ≥ 3.50 con Android SDK

```powershell
# 1. Variables de entorno (los valores de ejemplo solo sirven en local)
Copy-Item .env.example .env

# 2. PostgreSQL (puerto 55432) y Mailpit (http://localhost:8025)
docker compose up -d

# 3. API en http://localhost:8080 (Swagger: /swagger-ui.html)
cd backend
.\mvnw.cmd spring-boot:run

# 4. App en el emulador de Android
cd ..\mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1
```

¿Todo en contenedores? Usa `docker compose --profile app up -d --build`.

### Cuentas de prueba (solo en el perfil `dev`)

| Rol | Correo | Contraseña |
|-----|--------|------------|
| Administrador | `admin@mediturno.dev` | `MediTurno2026*` |
| Médico | `andres.rojas@mediturno.dev` | `MediTurno2026*` |
| Paciente | `paciente1@mediturno.dev` | `MediTurno2026*` |

Son cuentas ficticias que solo existen en la base de datos local. Los perfiles `test` y `prod` no las cargan.
En producción, el primer administrador se crea con las variables `BOOTSTRAP_ADMIN_EMAIL` y `BOOTSTRAP_ADMIN_PASSWORD`.

## ✅ Pruebas

```powershell
cd backend; .\mvnw.cmd verify          # 126 pruebas: unitarias + integración con PostgreSQL real (Docker)
cd mobile;  flutter analyze; flutter test   # 81 pruebas de widgets, navegación y lógica
```

Las pruebas de integración levantan PostgreSQL con Testcontainers, así que las restricciones, los índices y las
migraciones se prueban de verdad, no con una base de datos en memoria.

## 📁 Estructura

```
mediturno/
├── backend/          API Spring Boot: un paquete por dominio (appointments, doctors, notifications…)
├── mobile/           App Flutter: lib/features/<dominio>/{data,domain,presentation}
├── docs/             Arquitectura, modelo de datos, rendimiento y guía de Firebase
└── docker-compose.yml
```

## 📚 Documentación

- [Arquitectura y decisiones técnicas](docs/arquitectura.md)
- [Modelo de datos](docs/modelo-datos.md)
- [Rendimiento: diagnóstico y resultados](docs/rendimiento.md)
- [Cómo activar las notificaciones push](docs/notificaciones-firebase.md)

## 🔒 Seguridad

- **Credenciales fuera del repositorio:** `.env`, keystores, `google-services.json` y las llaves de Firebase están en `.gitignore`.
- **Producción:** no tiene valores por defecto para secretos; si falta una variable, la API no arranca.
- **Errores:** siguen el estándar RFC 7807 y nunca exponen trazas ni detalles internos.

## 🗺️ Estado

- [x] Autenticación, perfiles, búsqueda de médicos y especialidades
- [x] Reserva con calendario, reprogramación, cancelación y registro de atención
- [x] Notificaciones, recordatorios y push
- [x] Panel administrativo con indicadores
- [x] Rediseño visual, logo animado y optimización de rendimiento
- [ ] Más pruebas de extremo a extremo
- [ ] Despliegue en la nube con CI/CD

---

<div align="center">

Desarrollado por **[dsebas28](https://github.com/dsebas28)** · Ingeniería de Sistemas

<sub>iOS: el código es compatible, pero compilar y firmar requiere macOS con Xcode.</sub>

</div>
