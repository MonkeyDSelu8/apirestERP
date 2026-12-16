import 'package:flutter/foundation.dart';

import '../models/estadisticas.dart';
import '../models/nomina.dart';
import '../services/api_exception.dart';
import '../services/nominas_service.dart';
import 'ajustes_provider.dart';

/// Estado de las pantallas de nóminas y del cuadro de mando.
class NominasProvider extends ChangeNotifier {
  final AjustesProvider _ajustes;
  final NominasService Function(String baseUrl) _crearServicio;

  NominasProvider(this._ajustes, {NominasService Function(String baseUrl)? crearServicio})
      : _crearServicio = crearServicio ?? NominasService.new;

  // Se crea con la URL actual: si se cambia en Ajustes, la siguiente llamada ya la usa
  NominasService get _servicio => _crearServicio(_ajustes.apiBaseUrl);

  // ---- Listado ----
  List<Nomina> nominas = [];
  bool cargando = false;
  String? error;

  // Filtros (null = sin filtrar)
  int? filtroMes;
  int? filtroAnio;

  // ---- Dashboard ----
  Estadisticas? estadisticas;
  bool cargandoEstadisticas = false;
  String? errorEstadisticas;

  Future<void> cargar({int? mes, int? anio}) async {
    filtroMes = mes;
    filtroAnio = anio;
    cargando = true;
    error = null;
    notifyListeners();
    try {
      nominas = await _servicio.listar(mes: mes, anio: anio);
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  /// Lanza ApiException: la pantalla muestra el mensaje en un SnackBar.
  Future<int> generar(int mes, int anio) async {
    final creadas = await _servicio.generar(mes, anio);
    await cargar(mes: mes, anio: anio); // enseña las nóminas recién creadas
    return creadas.length;
  }

  Future<Nomina> detalle(int id) => _servicio.detalle(id);

  Future<void> cargarEstadisticas() async {
    cargandoEstadisticas = true;
    errorEstadisticas = null;
    notifyListeners();
    try {
      estadisticas = await _servicio.estadisticas();
    } on ApiException catch (e) {
      errorEstadisticas = e.message;
    } finally {
      cargandoEstadisticas = false;
      notifyListeners();
    }
  }
}