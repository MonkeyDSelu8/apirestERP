import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../providers/ajustes_provider.dart';
import '../providers/ausencias_provider.dart';

/// Pantalla para cambiar la URL de la API (obligatoria segun el enunciado) y el empleado actual.
class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _url;
  late final TextEditingController _empleado;

  @override
  void initState() {
    super.initState();
    final ajustes = context.read<AjustesProvider>();
    _url = TextEditingController(text: ajustes.apiBaseUrl);
    _empleado = TextEditingController(text: ajustes.empleadoId.toString());
  }

  @override
  void dispose() {
    _url.dispose();
    _empleado.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AjustesProvider>().guardar(
          apiBaseUrl: _url.text,
          empleadoId: int.parse(_empleado.text.trim()),
        );
    if (!mounted) return;
    // Con la URL o el empleado nuevos hay que volver a pedir los datos
    final ausencias = context.read<AusenciasProvider>();
    ausencias.cargarMias();
    ausencias.cargarBandeja(ausencias.filtroBandeja);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajustes guardados')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL de la API',
                helperText: 'Emulador Android: http://10.0.2.2:8085/api',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final uri = Uri.tryParse(v?.trim() ?? '');
                return (uri == null || !uri.hasScheme || uri.host.isEmpty) ? 'Escribe una URL válida (http://...)' : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _empleado,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Id del empleado que usa la app',
                helperText: 'Mientras no haya inicio de sesión (2 = Lucía Pardo)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                return (n == null || n <= 0) ? 'Escribe un número mayor que 0' : null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _guardar, child: const Text('Guardar')),
            TextButton(
              onPressed: () {
                _url.text = apiBaseUrlPorDefecto;
                _empleado.text = empleadoIdPorDefecto.toString();
              },
              child: const Text('Volver a los valores por defecto'),
            ),
          ],
        ),
      ),
    );
  }
}
