import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ausencia.dart' show fechaCorta;
import '../../models/fichaje.dart';
import '../../providers/ajustes_provider.dart';
import '../../providers/fichajes_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/estado_vacio_o_error.dart';

/// Pantalla de fichaje del empleado actual: reloj, botón grande e historial de la semana.
class FichajeScreen extends StatefulWidget {
  const FichajeScreen({super.key});

  @override
  State<FichajeScreen> createState() => _FichajeScreenState();
}

class _FichajeScreenState extends State<FichajeScreen> {
  late final Timer _reloj;
  DateTime _ahora = DateTime.now();

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _ahora = DateTime.now()));
    // Se carga después del primer dibujado (no se puede llamar a notifyListeners durante el build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FichajesProvider>().cargar();
    });
  }

  @override
  void dispose() {
    _reloj.cancel();
    super.dispose();
  }

  Future<void> _fichar(bool entrada) async {
    final mensajero = ScaffoldMessenger.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    final provider = context.read<FichajesProvider>();
    try {
      final f = entrada ? await provider.ficharEntrada() : await provider.ficharSalida();
      final texto = entrada
          ? 'Entrada registrada a las ${horaCorta(f.horaEntrada)}'
          : 'Salida registrada a las ${horaCorta(f.horaSalida ?? '')}';
      mensajero.showSnackBar(SnackBar(content: Text(texto)));
    } on ApiException catch (e) {
      // Se enseña el "message" del backend (409: ya hay una entrada, no hay entrada abierta...)
      mensajero.showSnackBar(SnackBar(content: Text(e.message), backgroundColor: colorError));
    }
  }

  String _dos(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FichajesProvider>();
    final empleadoId = context.watch<AjustesProvider>().empleadoId;
    final abierto = p.abierto;
    final tema = Theme.of(context);

    if (p.error != null && p.semana.isEmpty) {
      return EstadoVacioOError(icono: Icons.cloud_off, mensaje: p.error!, alReintentar: p.cargar);
    }

    return RefreshIndicator(
      onRefresh: p.cargar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Text('Empleado n.º $empleadoId', style: tema.textTheme.bodySmall)),
          Center(
            child: Text(
              '${_dos(_ahora.hour)}:${_dos(_ahora.minute)}:${_dos(_ahora.second)}',
              style: tema.textTheme.displayMedium,
            ),
          ),
          Center(child: Text(fechaCorta(_ahora))),
          const SizedBox(height: 8),
          Center(
            child: Text(
              abierto == null ? 'Estás fuera' : 'Dentro desde las ${horaCorta(abierto.horaEntrada)}',
              style: tema.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 72,
            child: FilledButton.icon(
              onPressed: p.fichando ? null : () => _fichar(abierto == null),
              icon: Icon(abierto == null ? Icons.login : Icons.logout),
              label: Text(
                abierto == null ? 'Fichar entrada' : 'Fichar salida',
                style: tema.textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Esta semana', style: tema.textTheme.titleMedium)),
              Text('Total: ${p.totalHoras.toStringAsFixed(2)} h', style: tema.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          if (p.cargando && p.semana.isEmpty)
            const Center(child: CircularProgressIndicator())
          else if (p.semana.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: Text('Todavía no hay fichajes esta semana.')),
            )
          else
            for (final f in p.semana)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${diasSemana[f.fecha.weekday - 1]} ${fechaCorta(f.fecha)}'),
                subtitle: Text(
                  '${horaCorta(f.horaEntrada)} - ${f.horaSalida == null ? 'en curso' : horaCorta(f.horaSalida!)}',
                ),
                trailing: Text('${f.horasTrabajadas.toStringAsFixed(2)} h'),
              ),
        ],
      ),
    );
  }
}
