import 'package:flutter/material.dart';

import '../../models/nomina.dart';
import '../../widgets/formato.dart';


class NominaDetalleScreen extends StatelessWidget {
  final Nomina nomina;

  const NominaDetalleScreen({super.key, required this.nomina});

  @override
  Widget build(BuildContext context) {
    final n = nomina;
    return Scaffold(
      appBar: AppBar(title: Text('Nómina ${nombresMes[n.mes - 1]} ${n.anio}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(n.empleadoNombre, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Column(children: [
              _fila('Salario base', n.salarioBase),
              _fila('Comisiones', n.comisiones),
              _fila('Devengado', n.devengado, negrita: true),
              const Divider(height: 1),
              _fila('Seguridad Social', -n.cotizacionSS),
              _fila('IRPF', -n.retencionIrpf),
              const Divider(height: 1),
              _fila('Líquido a percibir', n.liquido, negrita: true),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _fila(String etiqueta, double valor, {bool negrita = false}) {
    final estilo = TextStyle(fontWeight: negrita ? FontWeight.bold : FontWeight.normal);
    return ListTile(
      dense: true,
      title: Text(etiqueta, style: estilo),
      trailing: Text(euros(valor), style: estilo),
    );
  }
}