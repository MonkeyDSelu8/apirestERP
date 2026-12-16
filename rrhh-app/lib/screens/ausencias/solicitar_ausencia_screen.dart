import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ausencia.dart';
import '../../providers/ausencias_provider.dart';
import '../../services/api_exception.dart';

/// Formulario para pedir una ausencia: tipo, fechas (con calendario) y motivo.
class SolicitarAusenciaScreen extends StatefulWidget {
  /// Se llama cuando la solicitud se crea bien (p. ej. para ir a "Mis ausencias").
  final VoidCallback? alEnviar;

  const SolicitarAusenciaScreen({super.key, this.alEnviar});

  @override
  State<SolicitarAusenciaScreen> createState() => _SolicitarAusenciaScreenState();
}

class _SolicitarAusenciaScreenState extends State<SolicitarAusenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  TipoAusencia _tipo = TipoAusencia.vacaciones;
  DateTime? _inicio;
  DateTime? _fin;
  bool _enviando = false;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha({required bool esInicio}) async {
    final hoy = DateTime.now();
    final actual = esInicio ? _inicio : (_fin ?? _inicio);
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual ?? hoy,
      firstDate: DateTime(hoy.year - 1),
      lastDate: DateTime(hoy.year + 2, 12, 31),
      helpText: esInicio ? 'Primer día de la ausencia' : 'Último día de la ausencia',
    );
    if (elegida == null) return;
    setState(() {
      if (esInicio) {
        _inicio = elegida;
        // Si el fin quedaba antes del nuevo inicio, se mueve al mismo dia
        if (_fin != null && _fin!.isBefore(elegida)) _fin = elegida;
      } else {
        _fin = elegida;
      }
    });
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enviando = true);
    // Se guardan antes del await: despues el contexto podria no existir
    final mensajero = ScaffoldMessenger.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    try {
      final creada = await context.read<AusenciasProvider>().solicitar(SolicitudAusencia(
            tipo: _tipo,
            fechaInicio: _inicio!,
            fechaFin: _fin!,
            motivo: _motivo.text,
          ));
      mensajero.showSnackBar(SnackBar(content: Text('Solicitud enviada: ${creada.dias} días, pendiente de aprobar')));
      _limpiar();
      widget.alEnviar?.call();
    } on ApiException catch (e) {
      // Se ensena el "message" que manda el backend (409 solape, dias insuficientes...)
      mensajero.showSnackBar(SnackBar(
        content: Text(e.message),
        backgroundColor: colorError,
      ));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _limpiar() {
    _formKey.currentState?.reset();
    _motivo.clear();
    setState(() {
      _tipo = TipoAusencia.vacaciones;
      _inicio = null;
      _fin = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dias = (_inicio != null && _fin != null && !_fin!.isBefore(_inicio!)) ? diasEntre(_inicio!, _fin!) : null;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<TipoAusencia>(
            initialValue: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo de ausencia', border: OutlineInputBorder()),
            items: TipoAusencia.values
                .map((t) => DropdownMenuItem(value: t, child: Text(t.etiqueta)))
                .toList(),
            onChanged: (t) => setState(() => _tipo = t ?? _tipo),
          ),
          const SizedBox(height: 16),
          _CampoFecha(
            etiqueta: 'Desde',
            fecha: _inicio,
            alPulsar: () => _elegirFecha(esInicio: true),
            validar: () => _inicio == null ? 'Elige el primer día' : null,
          ),
          const SizedBox(height: 16),
          _CampoFecha(
            etiqueta: 'Hasta',
            fecha: _fin,
            alPulsar: () => _elegirFecha(esInicio: false),
            validar: () {
              if (_fin == null) return 'Elige el último día';
              if (_inicio != null && _fin!.isBefore(_inicio!)) return 'No puede ser antes del primer día';
              if (_inicio != null && _fin!.year != _inicio!.year) return 'Pide una ausencia por cada año';
              return null;
            },
          ),
          if (dias != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Total: $dias ${dias == 1 ? 'día' : 'días'} naturales',
                  style: Theme.of(context).textTheme.bodyMedium),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _motivo,
            maxLength: 500,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Motivo (opcional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _enviando ? null : _enviar,
            icon: _enviando
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send),
            label: Text(_enviando ? 'Enviando…' : 'Enviar solicitud'),
          ),
        ],
      ),
    );
  }
}

/// Campo que abre el calendario al pulsarlo y se valida con el formulario.
class _CampoFecha extends StatelessWidget {
  final String etiqueta;
  final DateTime? fecha;
  final VoidCallback alPulsar;
  final String? Function() validar;

  const _CampoFecha({required this.etiqueta, required this.fecha, required this.alPulsar, required this.validar});

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      validator: (_) => validar(),
      builder: (estado) => InkWell(
        onTap: alPulsar,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: etiqueta,
            border: const OutlineInputBorder(),
            suffixIcon: const Icon(Icons.calendar_month),
            errorText: estado.errorText,
          ),
          child: Text(fecha == null ? 'Pulsa para elegir' : fechaCorta(fecha!)),
        ),
      ),
    );
  }
}
