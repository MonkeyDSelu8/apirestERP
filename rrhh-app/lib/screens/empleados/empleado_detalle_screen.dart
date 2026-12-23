import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ausencia.dart' show fechaCorta;
import '../../models/empleado.dart';
import '../../providers/empleados_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/formato.dart' show euros;
import 'empleado_form_screen.dart';

/// Ficha de un empleado, con acceso a editar y a darlo de baja.
class EmpleadoDetalleScreen extends StatefulWidget {
  final Empleado empleado;

  const EmpleadoDetalleScreen({super.key, required this.empleado});

  @override
  State<EmpleadoDetalleScreen> createState() => _EmpleadoDetalleScreenState();
}

class _EmpleadoDetalleScreenState extends State<EmpleadoDetalleScreen> {
  late Empleado _empleado = widget.empleado;

  Future<void> _editar() async {
    // El formulario devuelve el empleado ya guardado
    final cambiado = await Navigator.of(context).push<Empleado>(
      MaterialPageRoute(builder: (_) => EmpleadoFormScreen(empleado: _empleado)),
    );
    if (cambiado != null && mounted) setState(() => _empleado = cambiado);
  }

  Future<void> _darDeBaja() async {
    // Se guardan antes del await: después el contexto podría no existir
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    final provider = context.read<EmpleadosProvider>();

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dar de baja'),
        content: Text('¿Dar de baja a ${_empleado.nombreCompleto}? Dejará de aparecer en el listado y no podrá fichar.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Dar de baja')),
        ],
      ),
    );
    if (confirmado != true) return;

    try {
      await provider.darDeBaja(_empleado.id);
      mensajero.showSnackBar(const SnackBar(content: Text('Empleado dado de baja')));
      navegador.pop();
    } on ApiException catch (e) {
      mensajero.showSnackBar(SnackBar(content: Text(e.message), backgroundColor: colorError));
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _empleado;
    return Scaffold(
      appBar: AppBar(title: Text(e.nombreCompleto)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Dato('DNI', e.dni),
          _Dato('Email', e.email ?? '-'),
          _Dato('Teléfono', e.telefono ?? '-'),
          _Dato('Puesto', e.puesto ?? '-'),
          _Dato('Rol', e.rol.etiqueta),
          _Dato('Departamento', e.departamentoNombre ?? 'Sin departamento'),
          _Dato('Fecha de alta', e.fechaAlta == null ? '-' : fechaCorta(e.fechaAlta!)),
          _Dato('Salario bruto anual', e.salarioBrutoAnual == null ? '-' : euros(e.salarioBrutoAnual!)),
          _Dato('IRPF', e.porcentajeIrpf == null ? '-' : '${e.porcentajeIrpf!.toStringAsFixed(2)} %'),
          _Dato('Vacaciones al año', '${e.diasVacacionesAnuales} días'),
          _Dato('Estado', e.activo ? 'Activo' : 'De baja'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _editar,
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: e.activo ? _darDeBaja : null,
            icon: const Icon(Icons.person_off),
            label: const Text('Dar de baja'),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _Dato(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(etiqueta, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
