import 'package:flutter/material.dart';

import 'ajustes_screen.dart';
import 'ausencias/bandeja_ausencias_screen.dart';
import 'ausencias/mis_ausencias_screen.dart';
import 'ausencias/solicitar_ausencia_screen.dart';

/// Pantalla principal con NavigationBar.
/// Los demas paquetes (empleados, fichajes, nominas) anaden aqui su pestana.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pestana = 0;

  static const _titulos = ['Mis ausencias', 'Solicitar ausencia', 'Bandeja de ausencias'];

  @override
  Widget build(BuildContext context) {
    final paginas = [
      const MisAusenciasScreen(),
      SolicitarAusenciaScreen(alEnviar: () => setState(() => _pestana = 0)),
      const BandejaAusenciasScreen(),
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
        ],
      ),
    );
  }
}
