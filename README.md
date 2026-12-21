# ERP Meseta · Módulo RRHH (Grupo 5)

Módulo de **Recursos Humanos** del ERP «Meseta» (práctica integradora de SGE, curso 2026-2027).
Gestiona departamentos, empleados, fichajes, ausencias y vacaciones, y una nómina simplificada con comisiones.
Es el proveedor de datos de personas para el resto de módulos (integraciones I3, I5 e I7) y consume Ventas (I9).

| Pieza | Tecnología | Puerto |
|---|---|---|
| `rrhh-service` | Java 21 · Spring Boot 4.2 · Spring Data JPA · MySQL 8.4 | 8085 |
| `rrhh-app` | Flutter 3.x (Android + web) | 8095 (web) |
| `rrhh-db` | MySQL 8.4 | 3306 (en Docker) |

Versiones exactas en [`VERSIONES.txt`](VERSIONES.txt).

---

## Ejecutar con Docker (recomendado)

```
copy .env.example .env        # y cambia las contraseñas
docker compose up -d --build
```

- App: <http://localhost:8095>
- API (Swagger): <http://localhost:8085/swagger-ui.html> · contrato: <http://localhost:8085/v3/api-docs>
- Salud: <http://localhost:8085/actuator/health>

Apagar: `docker compose down` (con `-v` también se borran los datos).

## Ejecutar en local (desarrollo)

```
# 1. Base de datos
docker run -d --name rrhh-db -e MYSQL_DATABASE=rrhh -e MYSQL_USER=erp -e MYSQL_PASSWORD=erp -e MYSQL_ROOT_PASSWORD=root -p 3307:3306 mysql:8.4

# 2. Backend
cd rrhh-service
mvn spring-boot:run

# 3. App
cd rrhh-app
flutter pub get
flutter run -d chrome --web-port 8095
```

Más detalle y problemas frecuentes en [`docs/manual-instalacion.md`](docs/manual-instalacion.md).

## Variables de entorno

| Variable | Por defecto (local) | Para qué |
|---|---|---|
| `SERVER_PORT` | `8085` | Puerto del servicio |
| `SPRING_DATASOURCE_URL` | `jdbc:mysql://localhost:3307/rrhh` | Base de datos propia |
| `SPRING_DATASOURCE_USERNAME` / `_PASSWORD` | `erp` / (en `.env`) | Credenciales: **nunca en el repositorio** |
| `VENTAS_SERVICE_URL` | `http://localhost:8083` | Ventas (I9) |
| `VENTAS_STUB` | `true` | Datos de ventas simulados mientras Ventas no esté listo |
| `CORS_ALLOWED_ORIGINS` | `http://localhost:8080,http://localhost:8095` | Orígenes que pueden llamar a la API |
| `API_BASE_URL` (Flutter, al compilar) | `http://localhost:8085/api` | URL de la API en la app (también se cambia en Ajustes) |

## Tests

```
cd rrhh-service && mvn test        # el test contextLoads necesita MySQL arrancado
cd rrhh-app && flutter test
```

Colección Postman de ausencias: [`docs/postman/ausencias.postman_collection.json`](docs/postman/ausencias.postman_collection.json).

## Documentación

| Qué | Dónde |
|---|---|
| Contrato OpenAPI | [`docs/openapi.yaml`](docs/openapi.yaml) |
| Diagramas UML | [`docs/uml/`](docs/uml/) |
| Manual de instalación | [`docs/manual-instalacion.md`](docs/manual-instalacion.md) |
| Manual de usuario | [`docs/manual-usuario-ausencias.md`](docs/manual-usuario-ausencias.md) (cada paquete añade el suyo) |
| Análisis ERP-CRM | [`docs/analisis/`](docs/analisis/) |

## Equipo y reparto

| Paquete | Qué | Alumno/a |
|---|---|---|
| A | Departamentos, empleados, validación de DNI | Diana |
| B | Fichajes y horas trabajadas | ____ |
| C | Ausencias y vacaciones | Manuel |
| D | Nóminas (I9), estadísticas y Docker | Alejandro |

## Flujo de trabajo

- Ramas: `main` (estable, solo por PR) · `develop` (integración) · `feature/<tarea>` saliendo de `develop`.
- Commits con Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`…), cada uno con su cuenta.
- PR pequeños y revisados por otro compañero antes de fusionar.

## Uso de asistentes de IA

> El enunciado (apartado 13) pide declarar aquí qué herramientas de IA se han usado y para qué.
> **Cada miembro del grupo escribe su parte.**

- Paquete A: ____
- Paquete B: ____
- Paquete C: Manuel, he usado claude, la he usado para estructurar el microservicio y escribir codigo, ademas le he dado acceso al repositorio para que pueda ver como iban trabajando mis compañeros y coincidieran las cosas en comun. Sobre todo la he usado como apoyo para explicaciones de codigo y estructura.
- Paquete D: Alejandro, ha usado Claude (Anthropic) para guiar el desarrollo paso a paso del paquete D: estructura del backend en capas, calculadora de nómina, integración con Ventas (I9), estadísticas, pantallas de Flutter con fl_chart, resolución de errores de compilación, Git y Docker, y redacción de documentación (OpenAPI, guías).

Todo el código entregado ha sido revisado, probado y comprendido por su autor, que puede explicarlo y modificarlo en la defensa.

