import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/nominas_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/formato.dart';
import 'nomina_detalle_screen.dart';

/// Listado de nóminas con mes/año y botón para generarlas.
class NominasScreen extends StatefulWidget {
  const NominasScreen({super.key});

  @override
  State<NominasScreen> createState() => _NominasScreenState();
}

class _NominasScreenState extends State<NominasScreen> {
  late int _mes;
  late int _anio;
  bool _generando = false;

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    _mes = hoy.month;
    _anio = hoy.year;
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() => context.read<NominasProvider>().cargar(mes: _mes, anio: _anio);

  Future<void> _generar() async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<NominasProvider>();
    setState(() => _generando = true);
    try {
      final n = await provider.generar(_mes, _anio);
      messenger.showSnackBar(SnackBar(content: Text('Se han generado $n nóminas de ${nombresMes[_mes - 1]} $_anio.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message))); // 409, 503...
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NominasProvider>();
    final anios = List.generate(6, (i) => DateTime.now().year - 3 + i);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<int>(
                value: _mes,
                items: [
                  for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(nombresMes[i - 1])),
                ],
                onChanged: (v) {
                  setState(() => _mes = v!);
                  _cargar();
                },
              ),
              DropdownButton<int>(
                value: _anio,
                items: [for (final a in anios) DropdownMenuItem(value: a, child: Text('$a'))],
                onChanged: (v) {
                  setState(() => _anio = v!);
                  _cargar();
                },
              ),
              FilledButton.icon(
                onPressed: _generando ? null : _generar,
                icon: _generando
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.payments),
                label: const Text('Generar nóminas'),
              ),
            ],
          ),
        ),
        Expanded(child: _contenido(p)),
      ],
    );
  }

  Widget _contenido(NominasProvider p) {
    if (p.cargando) return const Center(child: CircularProgressIndicator());
    if (p.error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(p.error!, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _cargar, child: const Text('Reintentar')),
        ]),
      );
    }
    if (p.nominas.isEmpty) {
      return const Center(child: Text('No hay nóminas de este mes. Pulsa «Generar nóminas».'));
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        itemCount: p.nominas.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final n = p.nominas[i];
          return ListTile(
            title: Text(n.empleadoNombre),
            subtitle: Text('Base ${euros(n.salarioBase)} · Comisión ${euros(n.comisiones)}'),
            trailing: Text(euros(n.liquido), style: const TextStyle(fontWeight: FontWeight.bold)),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => NominaDetalleScreen(nomina: n)),
            ),
          );
        },
      ),
    );
  }
}