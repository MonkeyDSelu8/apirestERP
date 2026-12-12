import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ausencias_provider.dart';
import '../../widgets/ausencia_card.dart';
import '../../widgets/estado_vacio_o_error.dart';

/// Listado de las ausencias del empleado actual.
class MisAusenciasScreen extends StatefulWidget {
  const MisAusenciasScreen({super.key});

  @override
  State<MisAusenciasScreen> createState() => _MisAusenciasScreenState();
}

class _MisAusenciasScreenState extends State<MisAusenciasScreen> {
  @override
  void initState() {
    super.initState();
    // Se carga despues del primer dibujado (no se puede llamar a notifyListeners durante el build)
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AusenciasProvider>().cargarMias());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AusenciasProvider>();

    Widget contenido;
    if (p.cargandoMias && p.misAusencias.isEmpty) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (p.errorMias != null) {
      contenido = EstadoVacioOError(icono: Icons.cloud_off, mensaje: p.errorMias!, alReintentar: p.cargarMias);
    } else if (p.misAusencias.isEmpty) {
      contenido = const EstadoVacioOError(icono: Icons.beach_access, mensaje: 'Todavía no tienes ausencias.');
    } else {
      contenido = ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: p.misAusencias.length,
        itemBuilder: (_, i) => AusenciaCard(ausencia: p.misAusencias[i]),
      );
    }

    return RefreshIndicator(onRefresh: p.cargarMias, child: contenido);
  }
}
