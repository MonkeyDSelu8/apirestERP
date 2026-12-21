# Manual de usuario — Módulo de Nóminas y Panel (RRHH)

## 1. Acceso
1. Asegúrate de que los servicios están levantados (`docker compose ps`).
2. Abre la aplicación web de RRHH en `http://localhost:8095`.
3. En la barra de navegación principal, accede a las pestañas **Nóminas** y **Panel**.

## 2. Consultar nóminas existentes
1. Entra en la pestaña **Nóminas**.
2. Utiliza los filtros de **mes** y **año** en la parte superior para acotar el listado.
3. Si no hay nóminas para ese periodo, la pantalla mostrará el estado vacío.

## 3. Generar nóminas mensuales
1. Selecciona el **mes** (1–12) y el **año** (2000–2100) que deseas generar.
2. Pulsa el botón **Generar nóminas**.
3. **Resultado:**
   - **Correcto (`201`):** Se generan las nóminas de todos los empleados activos y se recarga el listado automáticamente.
   - **Duplicado (`409`):** Si algún empleado activo ya tiene nómina en ese mes y año, la operación se cancela (no se guarda ninguna) y aparece un aviso en la parte inferior (*SnackBar*).
   - **Servicio de Ventas no disponible (`503`):** Si el servicio externo de Ventas no responde, no se generan nóminas y se muestra un aviso de error controlado.

## 4. Ver el detalle de una nómina
1. En el listado de **Nóminas**, pulsa sobre un empleado.
2. Se abrirá la pantalla de detalle con el desglose completo:
   - **Salario base** (bruto anual / 12)
   - **Comisiones** (2 % de lo facturado, solo para empleados con rol `COMERCIAL`)
   - **Total devengado** (base + comisiones)
   - **Seguridad Social** (6,35 % sobre devengado)
   - **IRPF** (porcentaje asignado al empleado sobre devengado)
   - **Líquido a percibir** (devengado − SS − IRPF)

## 5. Cuadro de mando (Panel)
1. Entra en la pestaña **Panel**.
2. Consulta las tarjetas superiores de **KPIs** (coste salarial, absentismo y horas).
3. Revisa los gráficos interactivos:
   - **Plantilla por rol** (gráfico de barras).
   - **Coste salarial por mes** (gráfico de líneas).