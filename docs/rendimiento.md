# Rendimiento de MediTurno

Medición del 27 de noviembre de 2026 en el equipo de desarrollo: 8 núcleos, 11,8 GB de RAM y GPU NVIDIA
GTX 1650. Emulador Pixel 7, API 35, imagen Google Play, x86_64.

## Diagnóstico: de dónde venía la lentitud

La API **no** era el cuello de botella: responde en 11–52 ms. La lentitud venía sobre todo del entorno:

| Causa | Evidencia | Impacto |
|-------|-----------|---------|
| Emulador sin GPU (`hw.gpu.enabled=no`) | Todo se dibujaba por software: 634 ms por cuadro de media y 189 cuadros perdidos al abrir | **Principal** |
| Gradle con `-Xmx8G` + 4 GB de metaspace en un equipo de 12 GB | Windows comprimía hasta 2,4 GB de RAM, con solo 0,9–1,3 GB libres | Alto: todo el equipo pagina a disco |
| Servicios de bases de datos nativos que arrancan con Windows (3 SQL Server, PostgreSQL 14 y 18) | MediTurno usa el PostgreSQL de Docker (puerto 55432) | Medio: consumen RAM sin usarse en este proyecto |
| Modo debug (JIT) | En debug, Flutter compila en tiempo de ejecución | Normal en desarrollo; para medir se usa `--profile` |

## Cambios aplicados

### Backend
- **N+1 corregido**: `hibernate.default_batch_fetch_size=50`, que carga roles, especialidades y cuentas en lote con `IN (…)`,
  y `@EntityGraph(user)` en los listados de pacientes y médicos.
- **Compresión gzip** de las respuestas JSON (`server.compression`).
- **Índice `ix_appointments_start`** (migración V3, solo agrega): búsqueda administrativa por fechas e histórico del dashboard.
- **Consulta mensual del dashboard** reescrita por rango, para que pueda usar el índice en lugar de `date_trunc` sobre cada cita.
- **Inserciones por lotes** (`jdbc.batch_size`, `order_inserts`).
- **`mvnw spring-boot:run`** arranca con JIT de nivel 1 y `-Xmx768m`, solo en desarrollo.

### App
- **Paginación con desplazamiento infinito** en los listados administrativos (antes solo se veía la primera página).
- **Esqueletos de carga** con un único controlador de animación por lista.
- **El emblema se decodifica al tamaño mostrado** (`cacheWidth`), y no a 940 px.
- **Imágenes solo para íconos** (1,1 MB) fuera del paquete de la app, movidas a `mobile/design/`.
- **Desenfoque del splash** solo mientras es visible.
- **Hélice del login** en su propia capa (`RepaintBoundary`), quieta si el sistema pide reducir movimiento.
- **Registro HTTP en debug**: una línea por petición con su duración, en vez de ~15.

### Entorno
- **Emulador**: GPU del equipo (`hw.gpu.mode=host`) y 3 GB de RAM.
  La configuración anterior quedó en `config.ini.bak`, dentro de la carpeta del AVD.
- **Gradle**: `-Xmx3G`, caché de compilación, módulos en paralelo y el daemon se cierra tras 10 min sin uso.

## Resultados (antes → después)

| Métrica | Antes | Después |
|---------|-------|---------|
| Tiempo por cuadro en el emulador (media estable) | 634 ms | **13–19 ms** (≈ 60 fps) |
| Consultas SQL de `GET /admin/users` | 10 | **4** |
| Consultas SQL de `GET /admin/doctors` | 5 | **2** |
| Consultas SQL de `GET /admin/patients` | 4 | **1** |
| Tamaño de la disponibilidad de 2 semanas | 15 KB | **1,1 KB** (gzip) |
| APK de desarrollo para el emulador (`--target-platform android-x64`) | 114 MB | **40–53 MB** |
| Compilación incremental (profile) | — | ~3 min (la primera, sin caché: ~8,5 min) |

Notas:
- El login sigue en ~290 ms a propósito: BCrypt con costo 12 protege las contraseñas.
- Sobre el arranque en frío (≈ 3,6 s hasta el primer cuadro en el emulador): la mayor parte es la inicialización
  del motor de Flutter en un emulador x86. Las tres inicializaciones de `main()` se hicieron en paralelo, pero la
  mejora medida está dentro del margen de ruido.

## Recomendaciones para el equipo de desarrollo

1. **Medir siempre en modo profile**: `flutter run --profile`. El modo debug es varias veces más lento por diseño.
2. **Instalar solo la arquitectura del emulador**: `flutter build apk --profile --target-platform android-x64`.
3. **Liberar RAM** si no se usan en ese momento (requieren permisos de administrador; afectan a otros proyectos):
   ```powershell
   # Cambiar a inicio manual los servicios que MediTurno no usa
   Set-Service MSSQLSERVER -StartupType Manual; Stop-Service MSSQLSERVER
   Set-Service 'MSSQL$MSSQLSERVER01' -StartupType Manual; Stop-Service 'MSSQL$MSSQLSERVER01'
   Set-Service 'MSSQL$MSSQLSERVER02' -StartupType Manual; Stop-Service 'MSSQL$MSSQLSERVER02'
   Set-Service postgresql-x64-14 -StartupType Manual; Stop-Service postgresql-x64-14
   Set-Service postgresql-x64-18 -StartupType Manual; Stop-Service postgresql-x64-18
   ```
4. **Detener el daemon de Gradle** después de compilar, si el equipo se siente lento: `cd mobile/android; .\gradlew --stop`.
5. **Imagen del emulador**: una imagen `google_apis` (sin Play Store) ejecuta menos servicios en segundo plano y sigue
   sirviendo para FCM.
