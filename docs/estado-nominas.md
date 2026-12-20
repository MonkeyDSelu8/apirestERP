# Estado del paquete D (Nóminas, estadísticas, Docker y Flutter)

## Hecho
- [x] Entidad `Nomina` con restricción única (empleado, mes, año).
- [x] `CalculadoraNomina` con 3 tests; `NominaServiceTest` con 2 (409 y 503).
- [x] Generación mensual: `POST /api/nominas/generar` (201 / 409 / 503).
- [x] Listado con filtros y detalle: `GET /api/nominas` y `GET /api/nominas/{id}`.
- [x] Integración con Ventas (I9): `VentasPort`, `VentasClient` (timeout 3 s) y `VentasStub`.
- [x] `/api/estadisticas` en el formato común del ERP.
- [x] Manejo de errores (400, 404, 409, 503) y CORS por variable de entorno.
- [x] Flutter: modelos, servicio, provider, listado, detalle y dashboard con fl_chart.
- [x] Contrato OpenAPI de nóminas y estadísticas en `docs/openapi.yaml`.
- [x] Docker: compose verificado con el código del paquete (el Dockerfile y el compose son de C).

## Decisiones tomadas
- IRPF aplicado sobre (base + comisiones), igual que la Seguridad Social; el enunciado no lo especifica.
- Comisión del 2 % y SS del 6,35 % parametrizadas (`nomina.comision-porcentaje`, `nomina.ss-porcentaje`).
- Si algún empleado activo ya tiene nómina del mes, no se genera ninguna (409).
- La plantilla se agrupa por rol.
- En `home_screen.dart` y `main.dart` solo se añadieron las pestañas y el provider de nóminas.

## Pendiente / limitaciones conocidas
- El formato JSON de `GET /api/estadisticas/ventas-por-comercial` es **supuesto**
  (`[{ "comercialId": 2, "totalFacturado": 18000.00 }]`). Confirmar con el grupo 3.
- `VENTAS_STUB=true` por defecto; pasar a `false` cuando Ventas esté disponible.
- `horasTrabajadas` en `OrigenDatosRrhh` devuelve 0 hasta que lo complete el paquete B.
- Faltan tests de `EstadisticasService` y del controlador.
- Falta la colección Postman, los diagramas UML y el manual de usuario de nóminas.

## Cómo arrancar y probar
1. `copy .env.example .env` y poner contraseñas.
2. `docker compose up -d --build`.
3. API: `http://localhost:8085/swagger-ui.html`. App: `http://localhost:8095`.
4. Generar un mes con `POST /api/nominas/generar` `{ "mes": 11, "anio": 2026 }`; repetirlo debe dar 409.
5. Para probar el 503: `VENTAS_STUB=false` en `.env` y `docker compose up -d rrhh-service`.