# Estado del módulo de Nóminas y Estadísticas (Paquete D)

## 1. Qué está hecho y funciona
- **Generación mensual (`POST /api/nominas/generar`):** calcula salario base, comisiones (2% solo para rol `COMERCIAL`), cotización SS (6,35%), IRPF y líquido usando `BigDecimal` con `HALF_UP`. Transaccional (`@Transactional`).
- **Control de duplicados (`409 Conflict`):** se comprueba antes de llamar a Ventas y existe restricción única en BD por `(empleado, mes, año)`.
- **Integración con Ventas (19):** implementada con `VentasPort`, `VentasClient` (`RestClient`, timeout 3 s) y `VentasStub` (`ventas.stub=true`). Si Ventas no responde, devuelve `503 Service Unavailable`.
- **Listado y detalle (`GET /api/nominas` y `GET /api/nominas/{id}`):** filtros opcionales por `mes`, `anio` y `empleadoId`.
- **Estadísticas (`GET /api/estadisticas`):** devuelve `kpis` (coste salarial, horas, absentismo) y `series` (plantilla por rol, coste por mes).
- **Frontend Flutter:** listado con filtros y botón «Generar nóminas» (SnackBar para 409/503), detalle del desglose y cuadro de mando con `fl_chart`.
- **Docker:** verificado con `docker compose up -d --build` (corregida incompatibilidad de `intl` con `intl: any`).

## 2. Verificación de endpoints
- Se incluye la colección Postman en `docs/postman/nominas.postman_collection.json`.
- La verificación funcional de los endpoints (`201`, `409`, listado, detalle y `/api/estadisticas`) se ha realizado directamente en **Swagger UI** (`http://localhost:8085/swagger-ui.html`).

## 3. Decisiones y limitaciones conocidas
- **IRPF:** aplicado sobre `base + comisiones` (igual que la Seguridad Social), al no especificarlo el enunciado.
- **Formato JSON de Ventas:** se ha supuesto una lista de objetos con `comercialId` y `totalFacturado` (pendiente de confirmar con el grupo 3).
- **Horas trabajadas:** actualmente vale `0` en `/api/estadisticas` hasta que el compañero B complete su parte; el absentismo (C) ya es real.
- **Tests:** 5 tests propios (3 de `CalculadoraNomina` y 2 de `NominaService`). Pendiente añadir tests de controlador y de estadísticas.
