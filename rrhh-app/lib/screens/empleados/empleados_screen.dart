import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/empleado.dart';
import '../../providers/empleados_provider.dart';
import '../../widgets/estado_vacio_o_error.dart';
import 'empleado_detalle_screen.dart';
import 'empleado_form_screen.dart';

/// Directorio de empleados: búsqueda, filtro por rol y acceso a la ficha y al alta.
class EmpleadosScreen extends StatefulWidget {
  const EmpleadosScreen({super.key});

  @override
  State<EmpleadosScreen> createState() => _EmpleadosScreenState();
}

class _EmpleadosScreenState extends State<EmpleadosScreen> {
  @override
  void initState() {
    super.initState();
    // Se carga después del primer dibujado (no se puede llamar a notifyListeners durante el build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final p = context.read<EmpleadosProvider>();
      p.cargar();
      p.cargarDepartamentos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<EmpleadosProvider>();
    final visibles = p.visibles;

    Widget contenido;
    if (p.cargando && p.empleados.isEmpty) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (p.error != null) {
      contenido = EstadoVacioOError(icono: Icons.cloud_off, mensaje: p.error!, alReintentar: p.cargar);
    } else if (visibles.isEmpty) {
      contenido = const EstadoVacioOError(icono: Icons.search_off, mensaje: 'No hay empleados con ese filtro.');
    } else {
      contenido = ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: visibles.length,
        itemBuilder: (_, i) => _FilaEmpleado(empleado: visibles[i]),
      );
    }

    // Scaffold propio para poder poner el botón de "Nuevo" encima de la barra de pestañas
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<Empleado>(builder: (_) => const EmpleadoFormScreen()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: p.buscar,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Buscar por nombre o DNI',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Todos'),
                    selected: p.filtroRol == null,
                    onSelected: (_) => p.filtrarPorRol(null),
                  ),
                ),
                for (final rol in RolEmpleado.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(rol.etiqueta),
                      selected: p.filtroRol == rol,
                      onSelected: (_) => p.filtrarPorRol(rol),
                    ),
                  ),
              ],
            ),
          ),
          SwitchListTile(
            dense: true,
            title: const Text('Incluir empleados de baja'),
            value: p.incluirBajas,
            onChanged: p.cambiarIncluirBajas,
          ),
          Expanded(child: RefreshIndicator(onRefresh: p.cargar, child: contenido)),
        ],
      ),
    );
  }
}

class _FilaEmpleado extends StatelessWidget {
  final Empleado empleado;

  const _FilaEmpleado({required this.empleado});

  @override
  Widget build(BuildContext context) {
    final departamento = empleado.departamentoNombre ?? 'Sin departamento';
    return ListTile(
      leading: Icon(empleado.activo ? Icons.person : Icons.person_off),
      title: Text(empleado.nombreCompleto),
      subtitle: Text('${empleado.rol.etiqueta} · $departamento'),
      trailing: empleado.activo ? const Icon(Icons.chevron_right) : const Chip(label: Text('Baja')),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => EmpleadoDetalleScreen(empleado: empleado)),
      ),
    );
  }
}
