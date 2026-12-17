import 'package:flutter/material.dart';

import 'ajustes_screen.dart';
import 'ausencias/bandeja_ausencias_screen.dart';
import 'ausencias/mis_ausencias_screen.dart';
import 'ausencias/solicitar_ausencia_screen.dart';

import 'dashboard/dashboard_screen.dart';
import 'nominas/nominas_screen.dart';

/// Pantalla principal con NavigationBar.
/// Los demas paquetes (empleados, fichajes, nominas) anaden aqui su pestana.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // En la web se puede abrir directamente una pestana: http://localhost:8095/?pestana=2
  int _pestana = _pestanaInicial();

  static const _titulos = ['Mis ausencias', 'Solicitar ausencia', 'Bandeja de ausencias', 'Nóminas', 'Cuadro de mando'];

  static int _pestanaInicial() {
    final n = int.tryParse(Uri.base.queryParameters['pestana'] ?? '');
    return (n != null && n >= 0 && n < _titulos.length) ? n : 0;
  }

  @override
  void initState() {
    super.initState();
    // ...y la pantalla de ajustes con ?ajustes=1
    if (Uri.base.queryParameters['ajustes'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const AjustesScreen())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final paginas = [
      const MisAusenciasScreen(),
      SolicitarAusenciaScreen(alEnviar: () => setState(() => _pestana = 0)),
      const BandejaAusenciasScreen(),
      const NominasScreen(),
      const DashboardScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_pestana]),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AjustesScreen())),
          ),
        ],
      ),
      body: paginas[_pestana],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: 'Mis ausencias'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Solicitar'),
          NavigationDestination(icon: Icon(Icons.inbox_outlined), selectedIcon: Icon(Icons.inbox), label: 'Bandeja'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments), label: 'Nóminas'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Panel'),
        ],
      ),
    );
  }
}
