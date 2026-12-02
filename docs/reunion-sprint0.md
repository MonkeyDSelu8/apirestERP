# Reunión de grupo · Sprint 0 · Grupo 5 (RRHH)

**Fecha:** ____ · **Asistentes:** ____ · **Duración:** 30-45 min

> Objetivo: salir de la reunión con TODO esto decidido y apuntado.
> Lo que está en *cursiva* es una propuesta para discutir, no algo cerrado.

---

## 1. Reparto de paquetes y roles (apartado 6.2)

| Paquete | Qué hace | Alumno/a | Rol |
|---|---|---|---|
| A | Departamento y Empleado, CRUD, DNI, filtro por rol (I3, I5, I7) | | Coordinador/a |
| B | Fichajes: entrada/salida y horas trabajadas | | |
| C | Ausencias: solicitud, aprobación, solapes y días disponibles | Manuel | |
| D | Nóminas (I9), estadísticas y Docker | Alejandro | *DevOps* |

Roles a repartir: Coordinador/a · Responsable de integración · Responsable de calidad y documentación · Responsable DevOps.
**Hay que comunicárselos al profesor/a en la semana 1.**

## 2. Versiones (ver `VERSIONES.txt`)

- [ ] Java **21** para todos (cada uno con su `~/.m2/toolchains.xml`)
- [ ] Spring Boot **4.2.0** → ⚠️ el enunciado pide 3.x: ¿quién avisa al profesor/a?
- [ ] springdoc-openapi **3.x** (la 2.x no funciona con Boot 4)
- [ ] Flutter 3.x stable · MySQL 8.4

## 3. Estructura común del proyecto

- [ ] Paquete Java: *`com.meseta.rrhh`* (hoy hay dos: `com.meseta.rrhh` y `es.meseta.erp.rrhh`)
- [ ] Nombres de carpetas: *`controller`, `service`, `repository`, `entity`, `dto`, `exception`, `client`, `config`*
- [ ] Método de los DTO: *`from(entidad)`*
- [ ] Nombre de tablas en plural: *`@Table(name = "empleados")`, `"ausencias"`, `"nominas"`...*
- [ ] Puerto de la BD en local: *3306*
- [ ] **Quién crea el esqueleto** (`pom.xml`, `application.properties`, `GlobalExceptionHandler`, `ErrorResponse`) y lo sube a `develop`: ____

## 4. La entidad Empleado (la necesitan B, C y D)

Mientras A no la termine, todos usan **la misma** versión provisional. Campos mínimos que piden los demás:

| Campo | Lo necesita |
|---|---|
| id, nombre, apellidos, activo | todos |
| diasVacacionesAnuales (22) | C (ausencias) |
| rol, salarioBrutoAnual, porcentajeIrpf | D (nóminas) |
| dni, email, telefono, puesto, fechaAlta, departamento | A |

- [ ] ¿Quién sube el `Empleado` provisional común? ____ · ¿Fecha? ____

## 5. Git y forma de trabajar (apartado 5.10)

- [ ] Ramas: `main` (solo por PR) · `develop` (integración) · `feature/<tarea>` **saliendo de `develop`**
- [ ] Commits con Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`) y **cada uno con su cuenta**
- [ ] ¿Quién revisa los Pull Request a `develop`? ____
- [ ] Proteger `main` en GitHub para que solo entre por PR
- [ ] Tablero en GitHub Projects: ¿quién lo crea? ____

## 6. Contrato OpenAPI (hito H1: final de la semana 1)

- [ ] Cada paquete añade sus endpoints a `docs/openapi.yaml` (C ya está hecho)
- [ ] Revisar juntos el formato de error común (`timestamp, status, error, message, path`)
- [ ] El responsable de integración lo sube a `erp-integracion/contratos/`

## 7. Entregable E1

- [ ] Análisis ERP-CRM (≥ 3 ERP para nota alta): cada uno analiza la parte de Odoo de su paquete
- [ ] UML de cada paquete en `docs/uml/`
- [ ] `docs/openapi.yaml`

---

## Acuerdos tomados

1.
2.
3.

## Próxima reunión: ____
