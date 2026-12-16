import 'package:flutter/material.dart';

/// Mensaje centrado para listas vacias o errores, con boton opcional de reintentar.
class EstadoVacioOError extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final VoidCallback? alReintentar;

  const EstadoVacioOError({super.key, required this.icono, required this.mensaje, this.alReintentar});

  @override
  Widget build(BuildContext context) {
    // ListView para que funcione el "tirar hacia abajo para recargar"
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 48),
        Icon(icono, size: 56, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 16),
        Text(mensaje, textAlign: TextAlign.center),
        if (alReintentar != null) ...[
          const SizedBox(height: 16),
          Center(child: FilledButton.tonal(onPressed: alReintentar, child: const Text('Reintentar'))),
        ],
      ],
    );
  }
}
