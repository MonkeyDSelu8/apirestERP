# Análisis ERP-CRM · Paquete C: Ausencias

> Parte del entregable E1 (`docs/analisis.pdf`, RA1).
> Rellénalo **tú** mientras pruebas los ERP: es lo que te preguntarán en la defensa.
> Para nota alta: comparar **al menos 3 ERP** con criterios claros y justificar decisiones de diseño.

---

## 1. Cómo he montado Odoo

1. Abrir Docker Desktop.
2. En esta carpeta: `cd docs/analisis/odoo` y `docker compose up -d`
3. Abrir `http://localhost:8069` y crear una base de datos **con datos de demostración**.
4. Instalar la aplicación **Ausencias** (en inglés, *Time Off*).

Problemas que he tenido y cómo los he resuelto:

-

## 2. Qué he probado en Odoo (Ausencias / Time Off)

| Prueba | ¿Qué pasa en Odoo? | Captura |
|---|---|---|
| Un empleado pide vacaciones | | |
| El responsable las aprueba | | |
| El responsable las rechaza | | |
| Pido dos ausencias que se solapan | | |
| Pido más días de vacaciones de los que tengo | | |
| Pido una baja médica | | |
| ¿Dónde veo los días que me quedan? | | |

Estados por los que pasa una ausencia en Odoo:

-

## 3. Comparativa de ERP

| Criterio | Odoo | ERP 2: ____ | ERP 3: ____ | **Nuestro rrhh-service** |
|---|---|---|---|---|
| Tipos de ausencia | | | | VACACIONES, BAJA_MEDICA, PERMISO, OTRO |
| Estados | | | | PENDIENTE → APROBADA / RECHAZADA |
| Controla solapes | | | | Sí (409) |
| Días de vacaciones al año | | | | 22 por defecto, configurable |
| Quién aprueba | | | | Responsable (sin control de roles todavía) |
| App móvil | | | | Flutter (Android + web) |
| Días laborables o naturales | | | | Naturales |
| Licencia / precio | | | | Desarrollo propio |

Ideas para ERP 2 y 3: SAP Business One, Microsoft Dynamics 365, Holded, Factorial (especializado en RRHH), Sage.

## 4. Conclusiones y decisiones de diseño

¿Qué copio de Odoo? ¿Qué dejo fuera y por qué? (ej.: "Odoo cuenta días laborables; nosotros naturales porque es un modelo didáctico más simple")

-
-
-
