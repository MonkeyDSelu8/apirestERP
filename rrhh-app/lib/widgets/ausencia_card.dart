import 'package:flutter/material.dart';

import '../models/ausencia.dart';
import 'estado_chip.dart';

/// Tarjeta con los datos de una ausencia. Si se pasan [acciones], salen abajo (p. ej. Aprobar/Rechazar).
class AusenciaCard extends StatelessWidget {
  final Ausencia ausencia;
  final bool mostrarEmpleado;
  final List<Widget> acciones;

  const AusenciaCard({
    super.key,
    required this.ausencia,
    this.mostrarEmpleado = false,
    this.acciones = const [],
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final a = ausencia;
    final dias = a.dias == 1 ? '1 día' : '${a.dias} días';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(a.tipo.etiqueta, style: textos.titleMedium)),
                EstadoChip(a.estado),
              ],
            ),
            if (mostrarEmpleado) Text(a.empleadoNombre, style: textos.bodyMedium),
            const SizedBox(height: 4),
            Text('${fechaCorta(a.fechaInicio)} → ${fechaCorta(a.fechaFin)}  ·  $dias',
                style: textos.bodyMedium),
            if (a.motivo != null && a.motivo!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(a.motivo!, style: textos.bodySmall),
              ),
            if (acciones.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: acciones),
            ],
          ],
        ),
      ),
    );
  }
}
