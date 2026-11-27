# Activar las notificaciones push (Firebase Cloud Messaging)

MediTurno funciona **sin Firebase**: las notificaciones llegan al centro de notificaciones de la app
(pestaña *Avisos* del paciente y campana del médico), con badge de no leídas que se refresca cada 60 s.
Firebase solo añade el **push** al teléfono (también con la app cerrada).

> Ningún archivo de credenciales se versiona: `google-services.json`, `GoogleService-Info.plist` y
> `firebase-service-account*.json` ya están en `.gitignore`.

## 1. Crear el proyecto (gratis)

1. Entra a <https://console.firebase.google.com> → **Agregar proyecto** → nombre `mediturno` (Analytics opcional).
2. En el proyecto: **Agregar app → Android**.
   - Nombre del paquete: `com.mediturno.mediturno`
   - Descarga `google-services.json` y cópialo en `mobile/android/app/google-services.json`.
3. (iOS, requiere Mac) **Agregar app → iOS** con el bundle id de `ios/Runner.xcodeproj`, descarga
   `GoogleService-Info.plist`, agrégalo a `ios/Runner` desde Xcode y activa las capacidades
   *Push Notifications* y *Background Modes → Remote notifications*. Sube la llave APNs en
   *Configuración del proyecto → Cloud Messaging*.

## 2. Backend: cuenta de servicio

1. *Configuración del proyecto → Cuentas de servicio → Generar nueva clave privada*.
2. Guarda el JSON **fuera del repositorio**, por ejemplo `C:\secrets\mediturno-firebase.json`.
3. Define la variable de entorno antes de arrancar el backend:

```powershell
$env:FIREBASE_CREDENTIALS_FILE = 'C:\secrets\mediturno-firebase.json'
.\mvnw.cmd spring-boot:run
```

En el log debe aparecer `Push activado con Firebase Cloud Messaging`. Sin la variable verás
`Push desactivado … (solo centro de notificaciones)`.

Con Docker Compose, monta el archivo como volumen de solo lectura y apunta la variable a la ruta montada.

## 3. App móvil

```powershell
cd mobile
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1 --dart-define=FIREBASE_ENABLED=true
```

- Si existe `google-services.json`, Gradle aplica el plugin de Google Services automáticamente.
- Al iniciar sesión la app pide permiso de notificaciones (Android 13+) y registra el dispositivo en
  `POST /api/v1/notifications/devices`; al cerrar sesión lo da de baja.
- Si `FIREBASE_ENABLED=true` pero falta la configuración, la app lo registra en consola y sigue sin push.

## Cómo funciona

| Evento | Paciente | Médico |
|--------|----------|--------|
| Reserva | "Cita reservada" + recordatorios 24 h y 1 h antes | "Nueva cita por confirmar" |
| Confirmación | "Cita confirmada" | — |
| Reprogramación | "Cita reprogramada" (+ recordatorios nuevos; los viejos se descartan) | "Cita reprogramada" |
| Cancelación | aviso si la canceló otra persona | aviso si la canceló otra persona |
| Aviso administrativo | según público elegido | según público elegido |

- Las notificaciones se crean **después** de confirmar la transacción de la cita (si la reserva falla, no se notifica).
- Un despachador cada 30 s entrega las pendientes con `FOR UPDATE SKIP LOCKED` (seguro con varias instancias).
- Antes de enviar un recordatorio se verifica que la cita siga activa; las preferencias del usuario se respetan
  por categoría (recordatorios, cambios, avisos) y el push se puede apagar sin perder el centro de notificaciones.
- Fallo de FCM → reintento a 1, 2 y 4 minutos; los tokens inválidos se eliminan automáticamente.
- El push solo lleva título, texto y el id de la cita; nunca datos clínicos.
