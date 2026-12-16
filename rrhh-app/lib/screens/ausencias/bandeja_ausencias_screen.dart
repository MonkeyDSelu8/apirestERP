import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ausencia.dart';
import '../../providers/ausencias_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/ausencia_card.dart';
import '../../widgets/estado_vacio_o_error.dart';

/// Bandeja del responsable: filtra por estado y aprueba o rechaza las pendientes.
class BandejaAusenciasScreen extends StatefulWidget {
  const BandejaAusenciasScreen({super.key});

  @override
  State<BandejaAusenciasScreen> createState() => _BandejaAusenciasScreenState();
}

class _BandejaAusenciasScreenState extends State<BandejaAusenciasScreen> {
  /// Ids que se estan aprobando/rechazando ahora mismo (para desactivar sus botones).
  final Set<int> _ocupadas = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<AusenciasProvider>();
      p.cargarBandeja(p.filtroBandeja);
    });
  }

  Future<void> _resolver(Ausencia a, {required bool aprobar}) async {
    final p = context.read<AusenciasProvider>();
    final mensajero = ScaffoldMessenger.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    setState(() => _ocupadas.add(a.id));
    try {
      final r = aprobar ? await p.aprobar(a.id) : await p.rechazar(a.id);
      mensajero.showSnackBar(SnackBar(content: Text('Ausencia de ${r.empleadoNombre} ${r.estado.etiqueta.toLowerCase()}')));
    } on ApiException catch (e) {
      mensajero.showSnackBar(SnackBar(content: Text(e.message), backgroundColor: colorError));
    } finally {
      if (mounted) setState(() => _ocupadas.remove(a.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AusenciasProvider>();

    Widget lista;
    if (p.cargandoBandeja && p.bandeja.isEmpty) {
      lista = const Center(child: CircularProgressIndicator());
    } else if (p.errorBandeja != null) {
      lista = EstadoVacioOError(
          icono: Icons.cloud_off, mensaje: p.errorBandeja!, alReintentar: () => p.cargarBandeja(p.filtroBandeja));
    } else if (p.bandeja.isEmpty) {
      lista = const EstadoVacioOError(icono: Icons.inbox, mensaje: 'No hay ausencias con este filtro.');
    } else {
      lista = ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: p.bandeja.length,
        itemBuilder: (_, i) {
          final a = p.bandeja[i];
          final ocupada = _ocupadas.contains(a.id);
          return AusenciaCard(
            ausencia: a,
            mostrarEmpleado: true,
            acciones: a.estado != EstadoAusencia.pendiente
                ? const []
                : [
                    TextButton(
                      onPressed: ocupada ? null : () => _resolver(a, aprobar: false),
                      child: const Text('Rechazar'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: ocupada ? null : () => _resolver(a, aprobar: true),
                      child: const Text('Aprobar'),
                    ),
                  ],
          );
        },
      );
    }

    return Column(
      children: [
        // Filtro por estado (null = todas)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              for (final e in <EstadoAusencia?>[null, ...EstadoAusencia.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e == null ? 'Todas' : e.etiqueta),
                    selected: p.filtroBandeja == e,
                    onSelected: (_) => p.cargarBandeja(e),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: RefreshIndicator(onRefresh: () => p.cargarBandeja(p.filtroBandeja), child: lista)),
      ],
    );
  }
}
