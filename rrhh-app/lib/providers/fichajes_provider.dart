import 'package:flutter/foundation.dart';

import '../models/fichaje.dart';
import '../services/api_exception.dart';
import '../services/fichaje_service.dart';
import 'ajustes_provider.dart';

/// Estado de la pantalla de fichaje del empleado actual (el de Ajustes).
class FichajesProvider extends ChangeNotifier {
  final AjustesProvider _ajustes;
  final FichajeService Function(String baseUrl) _crearServicio;

  FichajesProvider(this._ajustes, {FichajeService Function(String baseUrl)? crearServicio})
      : _crearServicio = crearServicio ?? FichajeService.new;

  FichajeService get _servicio => _crearServicio(_ajustes.apiBaseUrl);

  List<Fichaje> semana = [];
  bool cargando = false;
  bool fichando = false;
  String? error;

  /// Entrada de hoy que todavía no tiene salida, si la hay.
  Fichaje? get abierto {
    final hoy = DateTime.now();
    for (final f in semana) {
      if (f.abierto && f.fecha.year == hoy.year && f.fecha.month == hoy.month && f.fecha.day == hoy.day) {
        return f;
      }
    }
    return null;
  }

  double get totalHoras => semana.fold(0.0, (suma, f) => suma + f.horasTrabajadas);

  /// Fichajes de esta semana, de lunes a domingo.
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final hoy = DateTime.now();
      final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
      final domingo = DateTime(lunes.year, lunes.month, lunes.day + 6);
      semana = await _servicio.historial(_ajustes.empleadoId, desde: lunes, hasta: domingo);
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  /// Lanzan ApiException si la API lo rechaza (409: ya hay entrada, no hay entrada abierta...).
  Future<Fichaje> ficharEntrada() => _fichar(() => _servicio.ficharEntrada(_ajustes.empleadoId));

  Future<Fichaje> ficharSalida() => _fichar(() => _servicio.ficharSalida(_ajustes.empleadoId));

  Future<Fichaje> _fichar(Future<Fichaje> Function() accion) async {
    fichando = true;
    notifyListeners();
    try {
      final fichaje = await accion();
      await cargar(); // refresca el historial y el total
      return fichaje;
    } finally {
      fichando = false;
      notifyListeners();
    }
  }
}
