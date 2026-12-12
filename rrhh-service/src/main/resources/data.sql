INSERT IGNORE INTO empleado
 (id, dni, nombre, apellidos, rol, puesto, salario_bruto_anual, porcentaje_irpf, dias_vacaciones_anuales, activo, fecha_alta) VALUES
 (1,'11111111H','Marta','Gil Herrero','DIRECCION','Directora',48000,22,22,true,'2020-01-01'),
 (2,'22222222J','Lucía','Pardo Martín','COMERCIAL','Comercial',30000,15,22,true,'2021-03-01'),
 (3,'33333333P','Diego','Sanz Ortega','COMERCIAL','Comercial',28000,14,22,true,'2022-05-01'),
 (4,'44444444A','Andrés','Rojo Calvo','ALMACEN','Responsable de almacén',22000,10,22,true,'2021-09-01'),
 (5,'55555555K','Elena','Ruiz Pastor','COMPRAS','Responsable de compras',27000,13,22,true,'2020-06-01'),
 (6,'66666666Q','Pablo','Vega Antón','ADMINISTRACION','Administrativo',24000,12,22,true,'2022-01-01');

-- Paquete C: ausencias de ejemplo (ids desde 100, como pide el enunciado)
-- Cumplen las reglas: sin solapes y vacaciones aprobadas <= 22 dias por empleado y anio
INSERT IGNORE INTO ausencia
 (id, empleado_id, tipo, fecha_inicio, fecha_fin, estado, motivo, fecha_solicitud, fecha_resolucion) VALUES
 (100, 2, 'VACACIONES',  '2026-08-03', '2026-08-07', 'APROBADA',  'Vacaciones de verano',          '2026-06-15 10:00:00', '2026-06-16 09:00:00'),
 (101, 3, 'PERMISO',     '2026-12-18', '2026-12-18', 'PENDIENTE', 'Mudanza',                       '2026-12-10 11:00:00', NULL),
 (102, 4, 'BAJA_MEDICA', '2026-11-02', '2026-11-06', 'APROBADA',  'Gripe',                         '2026-11-02 08:15:00', '2026-11-02 12:00:00'),
 (103, 5, 'VACACIONES',  '2026-12-22', '2026-12-31', 'PENDIENTE', 'Navidad',                       '2026-12-01 09:30:00', NULL),
 (104, 6, 'VACACIONES',  '2026-07-01', '2026-07-15', 'RECHAZADA', 'Coincide con el cierre contable','2026-05-20 16:00:00', '2026-05-21 10:00:00'),
 (105, 2, 'PERMISO',     '2026-12-28', '2026-12-28', 'PENDIENTE', 'Cita médica',                   '2026-12-11 12:00:00', NULL);
