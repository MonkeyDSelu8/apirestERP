import 'package:flutter/material.dart';

import '../models/ausencia.dart';

/// Etiqueta de color con el estado de la ausencia.
class EstadoChip extends StatelessWidget {
  final EstadoAusencia estado;

  const EstadoChip(this.estado, {super.key});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (fondo, texto, icono) = switch (estado) {
      EstadoAusencia.pendiente => (esquema.tertiaryContainer, esquema.onTertiaryContainer, Icons.schedule),
      EstadoAusencia.aprobada => (esquema.primaryContainer, esquema.onPrimaryContainer, Icons.check_circle),
      EstadoAusencia.rechazada => (esquema.errorContainer, esquema.onErrorContainer, Icons.cancel),
    };
    return Chip(
      avatar: Icon(icono, size: 18, color: texto),
      label: Text(estado.etiqueta, style: TextStyle(color: texto)),
      backgroundColor: fondo,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
