# MediTurno

Plataforma de gestión de citas médicas: aplicación móvil Flutter (Android/iOS) + API REST Spring Boot + PostgreSQL.

> Estado: **Fase 5 completada** (núcleo de Flutter: tema, navegación por rol, red con renovación de sesión). Ver [docs/arquitectura.md](docs/arquitectura.md)
> y [docs/modelo-datos.md](docs/modelo-datos.md).

## Stack

| Capa | Tecnología |
|------|------------|
| Móvil | Flutter 3.50 · Dart · Material 3 · Riverpod · GoRouter · Dio · Freezed |
| Backend | Java 21 · Spring Boot 3.5 · Spring Security · JPA/Hibernate · Flyway · springdoc-openapi |
| Datos | PostgreSQL 16 |
| Infraestructura | Docker · Docker Compose · Mailpit (SMTP de desarrollo) |

## Estructura

```
mediturno/
├── backend/            API Spring Boot (Maven)
├── mobile/             App Flutter
├── docs/               Documentación técnica
├── docker-compose.yml  PostgreSQL, Mailpit y backend (perfil "app")
└── .env.example        Plantilla de variables de entorno
```

## Requisitos (Windows)

- JDK 21 (`JAVA_HOME` apuntando al JDK 21 para compilar el backend)
- Docker Desktop
- Flutter estable (≥ 3.50) y Android Studio con Android SDK + **cmdline-tools**
- Git

## Puesta en marcha

```powershell
# 1. Variables de entorno
Copy-Item .env.example .env

# 2. Infraestructura (PostgreSQL en el puerto 55432 del host, Mailpit :8025)
docker compose up -d

# 3. Backend (perfil dev) -> http://localhost:8080
cd backend
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-21.0.10'   # ajusta a tu ruta del JDK 21
.\mvnw.cmd spring-boot:run

# 4. App móvil (emulador Android)
cd ..\mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1
```

Alternativa con todo en contenedores: `docker compose --profile app up -d --build`.

### URLs útiles (desarrollo)

| Servicio | URL |
|----------|-----|
| Swagger UI | http://localhost:8080/swagger-ui.html |
| Health | http://localhost:8080/actuator/health |
| Mailpit | http://localhost:8025 |

### Datos de desarrollo

Con el perfil `dev` se cargan usuarios **ficticios** (`admin@mediturno.dev`, `laura.gomez@mediturno.dev`,
`paciente1@mediturno.dev`, …) con la contraseña `MediTurno2026*`. Solo existen en la base local;
los perfiles `test` y `prod` no los cargan. Lista completa en [docs/modelo-datos.md](docs/modelo-datos.md).

## Pruebas

```powershell
# Backend: unitarias (*Test) + integración con Testcontainers (*IT). Requiere Docker activo.
cd backend; .\mvnw.cmd verify

# Móvil
cd mobile; flutter analyze; flutter test
```

## Seguridad

- Ninguna credencial real se versiona: `.env`, keystores, `google-services.json` y llaves de Firebase están en `.gitignore`.
- Los valores por defecto del perfil `dev` solo sirven para la base de datos local de Docker.
- El perfil `prod` no tiene valores por defecto para credenciales: si falta una variable, el arranque falla.

## iOS

El código es compatible con iOS, pero compilar y firmar requiere macOS con Xcode
(`flutter build ios`). No es posible desde Windows.
