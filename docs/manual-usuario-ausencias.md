# Manual de usuario · Ausencias (paquete C)

> Parte de `docs/manual-usuario.pdf` (RA3). Cada paquete escribe su apartado y luego se juntan en un PDF.
> Las capturas están en `docs/capturas/` (app en el navegador con los datos de ejemplo de `data.sql`).

La app **RRHH Meseta** permite a los empleados pedir vacaciones, permisos o bajas y al responsable aprobarlas o rechazarlas.
Funciona en el móvil (Android) y en el navegador.

---

## 1. Primeros pasos: Ajustes

La primera vez, comprueba que la app sabe dónde está el servidor:

1. Pulsa el icono ⚙️ arriba a la derecha.
2. **URL de la API**: la dirección del servidor de RRHH.
   - En el ordenador: `http://localhost:8085/api`
   - En el emulador de Android: `http://10.0.2.2:8085/api`
   - En un móvil real: la IP del ordenador, por ejemplo `http://192.168.1.20:8085/api`
3. **Id del empleado**: quién usa la app (por ahora no hay inicio de sesión). Ejemplo: `2` = Lucía Pardo.
4. Pulsa **Guardar**. Se recuerda para la próxima vez.

![Pantalla de ajustes](capturas/ajustes.png)

---

## 2. Pedir una ausencia (empleado)

1. En la barra de abajo, pulsa **Solicitar**.
2. Elige el **tipo**: Vacaciones, Baja médica, Permiso u Otro.
3. Pulsa **Desde** y elige el primer día en el calendario.
4. Pulsa **Hasta** y elige el último día. Debajo verás el total de días.
5. Si quieres, escribe un **motivo** (máximo 500 caracteres).
6. Pulsa **Enviar solicitud**.

Si todo va bien, aparece abajo *"Solicitud enviada: 5 días, pendiente de aprobar"* y la app te lleva a **Mis ausencias**.

![Formulario para solicitar una ausencia](capturas/solicitar.png)

### Mensajes que pueden salir

| Mensaje | Qué significa | Qué hacer |
|---|---|---|
| *La ausencia se solapa con otra ya solicitada o aprobada* | Ya tienes una ausencia pendiente o aprobada en alguno de esos días | Cambia las fechas |
| *Días de vacaciones insuficientes en 2026: disponibles 2, solicitados 5* | Solo te quedan esos días de vacaciones este año (22 por defecto) | Pide menos días |
| *La ausencia no puede pasar de un año a otro* | Por ejemplo, del 28 de diciembre al 3 de enero | Pide dos ausencias: una por cada año |
| *El empleado … no está activo* | El empleado está dado de baja en la empresa | Habla con RRHH |
| *No se puede conectar con el servidor* | La app no encuentra el servidor | Revisa la URL en Ajustes o que el servidor esté encendido |

> Las **bajas médicas, permisos y "otro" no gastan días de vacaciones**.

---

## 3. Ver mis ausencias (empleado)

Pulsa **Mis ausencias**. Verás todas tus ausencias, de la más reciente a la más antigua, con:

- el tipo y las fechas,
- los días que ocupa (naturales, contando el primero y el último),
- el estado con un color:
  - **Pendiente** (rosa, con un reloj): esperando respuesta
  - **Aprobada** (azul, con un ✓)
  - **Rechazada** (rojo, con una ✗)

Desliza la lista hacia abajo para **actualizarla**.

![Listado de mis ausencias](capturas/mis-ausencias.png)

---

## 4. Aprobar o rechazar (responsable)

1. Pulsa **Bandeja**.
2. Arriba puedes filtrar: **Todas**, **Pendiente** (la opción de inicio), **Aprobada** o **Rechazada**.
   Las pendientes salen de la más antigua a la más nueva: así se atiende primero a quien lleva más tiempo esperando.
3. En cada ausencia pendiente pulsa **Aprobar** o **Rechazar**.

Sale un aviso con el resultado, por ejemplo *"Ausencia de Elena Ruiz Pastor aprobada"*, y la lista se actualiza.

![Bandeja del responsable con aprobar y rechazar](capturas/bandeja.png)

### Mensajes que pueden salir

| Mensaje | Qué significa |
|---|---|
| *No se puede aprobar la ausencia 105: ya está APROBADA* | Otra persona la resolvió antes. Actualiza la lista |
| *Días de vacaciones insuficientes…* | Desde que se pidió, al empleado le aprobaron otras vacaciones y ya no le quedan días |

> Una ausencia **aprobada o rechazada ya no se puede cambiar**.
