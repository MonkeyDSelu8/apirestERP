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

- **La base de datos tiene que llevar datos de demostración.** Sin ellos no hay empleados ni días de vacaciones asignados, y no se puede probar nada. Solución: marcar *Demo data* al crear la base de datos.
- **Los datos no se pierden al apagar.** Para parar Odoo uso `docker compose stop` (o `down`, sin `-v`). Las pruebas se guardan en los volúmenes de Docker `odoo_odoo_db_data` y `odoo_odoo_web_data`, así que al volver a arrancar sigue todo igual.
- **Puerto ocupado.** Odoo usa el `8069`. Si otro programa lo usa, se cambia el puerto de la izquierda en `docker-compose.yml` (por ejemplo `8070:8069`).

## 2. Qué he probado en Odoo (Ausencias / Time Off)

| Prueba | ¿Qué pasa en Odoo? | Captura |
|---|---|---|
| Un empleado pide vacaciones |Pides dias, se pone en espera de aprobación, bajan los dias disponibles en tu tablero |[prueba 1](capturas/prueba1/) |
| El responsable las aprueba |Tenia un estado pendiente, una vez aprobadas cambia el estado a aprobado | [prueba 2](capturas/prueba2/)|
| El responsable las rechaza |La rechaza, vuelves a tener los dias, cambia el estado a rechazada | [prueba 3](capturas/prueba3/)|
| Pido dos ausencias que se solapan |No me deja pedirla porque se solapan los dias | [prueba 4](capturas/prueba4/)|
| Pido más días de vacaciones de los que tengo |Deja seleccionar y hacer los pasos hasta que mandas para aprobar, que salta un mensaje con que no tienes tantos dias disponibles | [prueba 5](capturas/prueba5/)|
| Pido una baja médica |Mandas la ausencia y queda en pendiente de aprobar, tus dias no cambian aunque las aprueben| [prueba 6](capturas/prueba6/)|
| ¿Dónde veo los días que me quedan? | En el tablero| [panel](capturas/prueba1/odoo-panel.png) |
| Tipos de ausencia y estados | Hay varios tipos (vacaciones pagadas, enfermedad...) y las ausencias se pueden agrupar por estado | [prueba 7](capturas/prueba7/) |

Estados por los que pasa una ausencia en Odoo:
Pendiente, aprobada, rechazada, primera aprobacion, segunda aprobacion, cancelada

## 3. Comparativa de ERP

| Criterio | Odoo | ERP 2: Factorial | ERP 3: Microsoft Dynamics 365 Human Resources | **Nuestro rrhh-service** |
|---|---|---|---|---|
| Tipos de ausencia | VACACIONES PAGADAS, AUSENCIA POR ENFERMEDAD... | Por defecto vacaciones, baja por enfermedad y maternidad/paternidad; el administrador puede crear más | Los define cada empresa ("leave types"), con sus propias reglas | VACACIONES, BAJA_MEDICA, PERMISO, OTRO |
| Estados | PARA APROBAR, APROBADO, RECHAZADO, CANCELADO | Solicitud pendiente que el aprobador acepta o rechaza | Borrador, enviada, denegada; y en el flujo: en revisión, aprobada, fallida, cancelada | PENDIENTE → APROBADA / RECHAZADA |
| Controla solapes | SÍ, NO DEJA GUARDAR Y SALE UN AVISO | Calendario compartido del equipo para ver coincidencias; la documentación no dice que lo bloquee | La documentación no lo explica | Sí (409) |
| Días de vacaciones al año | 20, SE PUEDE CONFIGURAR | Contadores/políticas configurables por empleado | Planes de acumulación ("accruals") configurables; una solicitud "falla" si no hay saldo al aprobar | 22 por defecto, configurable |
| Quién aprueba | EL RESPONSABLE, EL EMPLEADO PUEDE CANCELAR PERO NUNCA APROBAR | El aprobador asignado; flujos de aprobación de varios niveles | Lo decide el flujo de trabajo (workflow); sin flujo se aprueban solas | Responsable (sin control de roles todavía) |
| App móvil | SÍ | Sí, y los responsables aprueban desde el móvil | Sí, la app de RRHH en Microsoft Teams (móvil y escritorio) | Flutter (Android + web) |
| Días laborables o naturales | LABORABLES (todo septiembre = 22 días, prueba 5) | Se elige por contador: laborables o naturales | Laborables: no cuenta fines de semana ni festivos del calendario | Naturales |
| Licencia / precio | TIENE DIFERENTES PLANES | De pago: desde 5 € por persona y mes (España) | De pago: 135 $ por usuario y mes (pago anual) | Desarrollo propio |

## 4. Conclusiones y decisiones de diseño

### En qué nos parecemos

- Los cuatro sistemas siguen el mismo ciclo básico: el empleado **pide** una ausencia, queda **pendiente** y un responsable la **aprueba** o la **rechaza**. Nuestros estados (PENDIENTE, APROBADA y RECHAZADA) son los mismos que usan Odoo, Factorial y Dynamics 365.
- Todos **controlan los días de vacaciones** de cada empleado y no dejan pedir más de los que quedan. Nuestra app, igual que Odoo, también **impide pedir dos ausencias en los mismos días** (devuelve un 409).
- Todos tienen **varios tipos de ausencia** y solo las vacaciones gastan días: una baja médica no resta vacaciones ni en Odoo (prueba 6) ni en nuestra app.

### Qué hacemos distinto y por qué

- **Días naturales o laborables.** Odoo y Dynamics 365 cuentan solo **días laborables** (en la prueba 5, todo septiembre contó 22 días). Nosotros contamos **días naturales** porque es más sencillo: contar laborables exige un calendario de festivos. Factorial deja elegirlo en cada tipo de ausencia, y sería una buena mejora.
- **Cuándo se descuentan los días.** Odoo resta los días **al pedir** la ausencia (prueba 1). Nosotros solo contamos las ausencias **aprobadas**, y **volvemos a comprobar los días al aprobar**, porque entre que se pide y se aprueba pueden aprobarse otras. Dynamics 365 hace lo mismo que nosotros: si al aprobar no queda saldo, la solicitud falla. Así no se "reservan" días con solicitudes que luego se rechazan.
- **Ausencias rechazadas.** En Odoo una ausencia rechazada se puede **volver a aprobar** (prueba 3). En nuestra app, APROBADA y RECHAZADA son **estados finales**: una decisión tomada no se cambia y queda un historial claro. Si el empleado quiere esas fechas, hace una solicitud nueva.
- **Quién aprueba.** Odoo, Factorial y Dynamics 365 tienen **roles** y **flujos de aprobación** (por ejemplo, primero el jefe y luego RRHH). Nuestra app **no tiene inicio de sesión**, así que cualquiera que use la API puede aprobar. Lo dejamos así porque el enunciado no pide autenticación, pero en una empresa real sería imprescindible.
- **Un solo año por ausencia.** No dejamos que una ausencia cruce de un año a otro (devuelve un 400), para saber siempre a qué año descontar los días. Es una regla sencilla que evita errores en el saldo.

### Qué copiaríamos en una versión futura

1. **Roles y aprobación por niveles**, como Factorial y Dynamics 365: que solo el responsable del empleado pueda aprobar.
2. **Cancelar una ausencia** por parte del propio empleado, como en Odoo, con un nuevo estado CANCELADA.
3. **Adjuntar documentos**, como el parte de baja, que Odoo permite en todas las ausencias (prueba 6).
4. **Elegir días laborables o naturales** en cada tipo de ausencia, como Factorial, con un calendario de festivos.
5. **Un calendario del equipo**, como Factorial, para que el responsable vea quién falta cada día antes de aprobar.

### Qué ERP recomendaríamos a Distribuciones Meseta

Para una empresa de **35 empleados**, Dynamics 365 se queda grande: es caro (unos 135 $ por usuario y mes) y está pensado para empresas grandes con flujos complejos. **Factorial** encaja mejor si solo se quiere gestionar RRHH: es sencillo, tiene app móvil y cuesta desde 5 € por persona y mes. **Odoo** es la mejor opción si la empresa quiere todo el ERP en uno (ventas, compras, inventario…), y su versión Community es gratuita.

Nuestro desarrollo propio tiene sentido porque se adapta exactamente a las reglas de Meseta y se integra con el resto de módulos del ERP del curso. A cambio, hay que mantenerlo nosotros y le faltan funciones que los ERP comerciales ya traen, como los roles o los adjuntos.

## 5. Fuentes

- Odoo: pruebas propias con Odoo 19 Community en Docker (apartado 2).
- Factorial: [Ausencias y aprobaciones (centro de ayuda)](https://help.factorialhr.com/about-absences-and-approvals) · [Contadores de días laborables](https://help.factorialhr.com/en_US/working-days-work-deduction) · [Contadores de días naturales](https://help.factorialhr.com/en_US/calendar-days-all-planning-tools) · [Funcionalidades](https://factorialhr.com/features) · [App en la App Store](https://apps.apple.com/es/app/factorial/id1479184236?l=en) · [Precios en España](https://factorial.es/pricing)
- Microsoft Dynamics 365 Human Resources: [Leave and absence overview](https://learn.microsoft.com/en-us/dynamics365/human-resources/hr-leave-and-absence-overview) · [Flujo de aprobación](https://learn.microsoft.com/en-gb/dynamics365/human-resources/hr-leave-and-absence-workflow) · [Tipos de ausencia](https://learn.microsoft.com/en-us/dynamics365/human-resources/hr-leave-and-absence-types) · [Acumulación de días](https://learn.microsoft.com/en-us/dynamics365/human-resources/hr-leave-and-absence-accrue) · [App en Teams](https://learn.microsoft.com/en-us/dynamics365/human-resources/hr-app) · [Precios](https://www.microsoft.com/en-us/dynamics-365/products/human-resources/pricing)
- Consultado el 21/12/2026. Los precios son de lista y pueden cambiar.
