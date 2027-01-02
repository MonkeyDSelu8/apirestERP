import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/empleado.dart';
import '../../providers/empleados_provider.dart';
import '../../services/api_exception.dart';

/// Formulario de alta y de edición de un empleado. Si [empleado] es null, es un alta.
class EmpleadoFormScreen extends StatefulWidget {
  final Empleado? empleado;

  const EmpleadoFormScreen({super.key, this.empleado});

  @override
  State<EmpleadoFormScreen> createState() => _EmpleadoFormScreenState();
}

class _EmpleadoFormScreenState extends State<EmpleadoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dni;
  late final TextEditingController _nombre;
  late final TextEditingController _apellidos;
  late final TextEditingController _email;
  late final TextEditingController _telefono;
  late final TextEditingController _puesto;
  late final TextEditingController _salario;
  late final TextEditingController _irpf;
  late RolEmpleado _rol;
  int? _departamentoId;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final e = widget.empleado;
    _dni = TextEditingController(text: e?.dni ?? '');
    _nombre = TextEditingController(text: e?.nombre ?? '');
    _apellidos = TextEditingController(text: e?.apellidos ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _telefono = TextEditingController(text: e?.telefono ?? '');
    _puesto = TextEditingController(text: e?.puesto ?? '');
    _salario = TextEditingController(text: e?.salarioBrutoAnual?.toString() ?? '');
    _irpf = TextEditingController(text: e?.porcentajeIrpf?.toString() ?? '');
    _rol = e?.rol ?? RolEmpleado.comercial;
    _departamentoId = e?.departamentoId;
  }

  @override
  void dispose() {
    _dni.dispose();
    _nombre.dispose();
    _apellidos.dispose();
    _email.dispose();
    _telefono.dispose();
    _puesto.dispose();
    _salario.dispose();
    _irpf.dispose();
    super.dispose();
  }

  /// "26400,50" o "26400.50" -> 26400.5; vacío -> null
  double? _numero(String texto) {
    final limpio = texto.trim().replaceAll(',', '.');
    return limpio.isEmpty ? null : double.tryParse(limpio);
  }

  String? _validarNumero(String? texto, {double? maximo}) {
    final t = (texto ?? '').trim();
    if (t.isEmpty) return null; // es opcional
    final n = _numero(t);
    if (n == null) return 'Escribe un número';
    if (n < 0) return 'No puede ser negativo';
    if (maximo != null && n > maximo) return 'No puede superar $maximo';
    return null;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    // Se guardan antes del await: después el contexto podría no existir
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    final provider = context.read<EmpleadosProvider>();
    final original = widget.empleado;

    final datos = DatosEmpleado(
      dni: _dni.text,
      nombre: _nombre.text,
      apellidos: _apellidos.text,
      email: _email.text,
      telefono: _telefono.text,
      puesto: _puesto.text,
      rol: _rol,
      // Lo que el formulario no pide se conserva, porque el PUT reemplaza todo
      fechaAlta: original?.fechaAlta ?? DateTime.now(),
      salarioBrutoAnual: _numero(_salario.text),
      porcentajeIrpf: _numero(_irpf.text),
      diasVacacionesAnuales: original?.diasVacacionesAnuales,
      activo: original?.activo,
      departamentoId: _departamentoId,
    );

    try {
      final guardado = original == null
          ? await provider.crear(datos)
          : await provider.actualizar(original.id, datos);
      mensajero.showSnackBar(SnackBar(content: Text(original == null ? 'Empleado creado' : 'Cambios guardados')));
      navegador.pop(guardado);
    } on ApiException catch (e) {
      // Se enseña el "message" del backend (409 DNI duplicado, 404 departamento...)
      mensajero.showSnackBar(SnackBar(content: Text(e.message), backgroundColor: colorError));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final departamentos = context.watch<EmpleadosProvider>().departamentos;
    // Si la lista aún no ha llegado, no se puede preseleccionar un departamento que no existe
    final seleccionado = departamentos.any((d) => d.id == _departamentoId) ? _departamentoId : null;

    return Scaffold(
      appBar: AppBar(title: Text(widget.empleado == null ? 'Nuevo empleado' : 'Editar empleado')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _dni,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'DNI', border: OutlineInputBorder()),
              validator: (v) => dniValido(v ?? '') ? null : 'DNI no válido: 8 dígitos y la letra correcta',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
              validator: (v) => (v ?? '').trim().isEmpty ? 'El nombre es obligatorio' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _apellidos,
              decoration: const InputDecoration(labelText: 'Apellidos', border: OutlineInputBorder()),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Los apellidos son obligatorios' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (opcional)', border: OutlineInputBorder()),
              validator: (v) {
                final t = (v ?? '').trim();
                return t.isNotEmpty && !t.contains('@') ? 'El email no es válido' : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefono,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Teléfono (opcional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _puesto,
              decoration: const InputDecoration(labelText: 'Puesto (opcional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<RolEmpleado>(
              initialValue: _rol,
              decoration: const InputDecoration(labelText: 'Rol', border: OutlineInputBorder()),
              items: RolEmpleado.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.etiqueta)))
                  .toList(),
              onChanged: (r) => setState(() => _rol = r ?? _rol),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              // La key hace que se rehaga cuando llega la lista y así queda preseleccionado
              key: ValueKey(departamentos.length),
              initialValue: seleccionado,
              decoration: const InputDecoration(labelText: 'Departamento', border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Sin departamento')),
                ...departamentos.map((d) => DropdownMenuItem<int?>(value: d.id, child: Text(d.nombre))),
              ],
              onChanged: (id) => setState(() => _departamentoId = id),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _salario,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Salario bruto anual en € (opcional)', border: OutlineInputBorder()),
              validator: (v) => _validarNumero(v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _irpf,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'IRPF en % (opcional)', border: OutlineInputBorder()),
              validator: (v) => _validarNumero(v, maximo: 100),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_guardando ? 'Guardando...' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
