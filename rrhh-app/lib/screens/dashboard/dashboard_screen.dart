import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/estadisticas.dart';
import '../../providers/nominas_provider.dart';
import '../../widgets/formato.dart';

/// Apartado del RRHH: tarjetas de KPIs y gráficos con fl_chart.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() => context.read<NominasProvider>().cargarEstadisticas();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NominasProvider>();

    if (p.cargandoEstadisticas && p.estadisticas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (p.errorEstadisticas != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(p.errorEstadisticas!, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _cargar, child: const Text('Reintentar')),
        ]),
      );
    }
    final e = p.estadisticas;
    if (e == null) return const SizedBox.shrink();

    final plantilla = e.serie('plantillaPorRol');
    final coste = e.serie('costeSalarialPorMes');

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final k in e.kpis) _KpiCard(kpi: k)],
          ),
          const SizedBox(height: 16),
          if (plantilla != null) _grafico(plantilla.etiqueta, _barras(plantilla.puntos)),
          if (coste != null) _grafico(coste.etiqueta, _linea(coste.puntos)),
        ],
      ),
    );
  }

  Widget _grafico(String titulo, Widget chart) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(height: 220, child: chart),
          ],
        ),
      ),
    );
  }

  FlTitlesData _titulos(List<Punto> puntos, int maxCaracteres) {
    const sinTitulos = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return FlTitlesData(
      topTitles: sinTitulos,
      rightTitles: sinTitulos,
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 52)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 28,
          interval: 1,
          getTitlesWidget: (valor, meta) {
            final i = valor.toInt();
            if (i < 0 || i >= puntos.length) return const SizedBox.shrink();
            final texto = puntos[i].etiqueta;
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                texto.length > maxCaracteres ? texto.substring(0, maxCaracteres) : texto,
                style: const TextStyle(fontSize: 11),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _barras(List<Punto> puntos) {
    if (puntos.isEmpty) return const Center(child: Text('Sin datos'));
    return BarChart(
      BarChartData(
        titlesData: _titulos(puntos, 4),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < puntos.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(toY: puntos[i].valor, width: 18, borderRadius: BorderRadius.circular(4)),
            ]),
        ],
      ),
    );
  }

  Widget _linea(List<Punto> puntos) {
    if (puntos.isEmpty) return const Center(child: Text('Sin datos'));
    return LineChart(
      LineChartData(
        titlesData: _titulos(puntos, 7),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [for (var i = 0; i < puntos.length; i++) FlSpot(i.toDouble(), puntos[i].valor)],
            isCurved: false,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final Kpi kpi;
  const _KpiCard({required this.kpi});

  @override
  Widget build(BuildContext context) {
    final valor = kpi.unidad == '€' ? euros(kpi.valor) : '${kpi.valor.toStringAsFixed(2)} ${kpi.unidad}';
    return SizedBox(
      width: 180,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kpi.etiqueta, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Text(valor, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}