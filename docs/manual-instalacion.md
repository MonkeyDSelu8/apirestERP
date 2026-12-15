# Manual de instalación · Módulo RRHH (Grupo 5)

> Base para `docs/manual-instalacion.pdf` (RA2). Cada paquete puede añadir lo suyo.

## Requisitos

| Para | Necesitas |
|---|---|
| Arrancarlo todo con Docker (recomendado) | Docker Desktop con Docker Compose v2 |
| Desarrollar el backend | JDK 21, Maven 3.9+ y MySQL 8.4 (o Docker) |
| Desarrollar la app | Flutter 3.x (canal stable) y Chrome o Android Studio |

Las versiones exactas están en `VERSIONES.txt`.

---

## Opción A: todo con Docker (base de datos + servicio + app)

1. Abre Docker Desktop y espera a que ponga **Engine running**.
2. En la carpeta raíz del repositorio, crea el fichero de contraseñas a partir del ejemplo:
   ```
   copy .env.example .env
   ```
   y cambia `DB_PASSWORD` y `DB_ROOT_PASSWORD`. **El `.env` no se sube a Git.**
3. Construye y arranca:
   ```
   docker compose up -d --build
   ```
   La primera vez tarda varios minutos (descarga imágenes y compila).
4. Comprueba que está todo arrancado:
   ```
   docker compose ps
   ```
5. Abre:
   - App: <http://localhost:8095>
   - API (Swagger): <http://localhost:8085/swagger-ui.html>
   - Salud del servicio: <http://localhost:8085/actuator/health>

Para apagar: `docker compose down` (añade `-v` para **borrar también los datos**).

### Variables de entorno (`.env`)

| Variable | Para qué |
|---|---|
| `DB_PASSWORD` / `DB_ROOT_PASSWORD` | Contraseñas de MySQL |
| `VENTAS_STUB` | `true` = datos de ventas simulados (I9) mientras el grupo 3 no tenga su API |
| `VENTAS_SERVICE_URL` | URL de ventas-service cuando `VENTAS_STUB=false` |
| `GHCR_ORG`, `VERSION` | Nombre y versión de las imágenes (`ghcr.io/<org>/rrhh-service:1.0`) |

---

## Opción B: en local, para desarrollar

### 1. Base de datos
```
docker run -d --name rrhh-db -e MYSQL_DATABASE=rrhh -e MYSQL_USER=erp -e MYSQL_PASSWORD=erp -e MYSQL_ROOT_PASSWORD=root -p 3307:3306 mysql:8.4
```
(Los valores por defecto de `application.properties` apuntan a `localhost:3307`.)

### 2. Backend
```
cd rrhh-service
mvn spring-boot:run
```
Los datos semilla (`data.sql`) se cargan solos al arrancar.

Tests (no necesitan base de datos):
```
mvn test -Dtest="Ausencia*,Absentismo*,CalculadoraNominaTest"
```

### 3. App Flutter
```
cd rrhh-app
flutter pub get
flutter run -d chrome --web-port 8095
```
Usa el puerto **8095**: es el que permite el CORS del backend.
En el emulador de Android, cambia la URL en **Ajustes** a `http://10.0.2.2:8085/api`.

---

## Problemas frecuentes

| Problema | Solución |
|---|---|
| `failed to connect to the docker API` | Docker Desktop no está arrancado |
| `port is already allocated` | Otro programa usa el puerto (8085, 8095 o 3307). Ciérralo o cambia el puerto en `docker-compose.yml` |
| La app dice *No se puede conectar con el servidor* | El backend no está arrancado o la URL de Ajustes es incorrecta |
| Error de CORS en la consola del navegador | La app no está en el puerto 8095 (o 8080) |
| `mvn test` falla en `contextLoads` | Ese test necesita MySQL arrancado |
| En el emulador de Android sale *El servidor tarda demasiado en responder* con `http://10.0.2.2:8085/api` | En algunos Windows con WSL, `10.0.2.2` (el `localhost` del PC visto desde el emulador) se queda colgado. Pon en Ajustes la **IP del PC** (`ipconfig` → Dirección IPv4), por ejemplo `http://192.168.1.40:8085/api` |

---

## APK de Android

```
cd rrhh-app
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:8085/api
```

El fichero queda en `rrhh-app/build/app/outputs/flutter-apk/app-release.apk`. Se instala arrastrándolo al emulador o con `adb install`.
En un móvil de verdad, cambia la URL en **Ajustes** a la IP del PC (el móvil y el PC tienen que estar en la misma wifi).
