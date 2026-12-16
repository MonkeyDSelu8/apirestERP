import 'package:flutter/foundation.dart';

import '../models/ausencia.dart';
import '../services/api_exception.dart';
import '../services/ausencia_service.dart';
import 'ajustes_provider.dart';

/// Estado de las pantallas de ausencias: listas, si esta cargando y el ultimo error.
class AusenciasProvider extends ChangeNotifier {
  final AjustesProvider _ajustes;
  final AusenciaService Function(String baseUrl) _crearServicio;

  AusenciasProvider(this._ajustes, {AusenciaService Function(String baseUrl)? crearServicio})
      : _crearServicio = crearServicio ?? AusenciaService.new;

  // Se crea con la URL actual: si se cambia en Ajustes, la siguiente llamada ya la usa
  AusenciaService get _servicio => _crearServicio(_ajustes.apiBaseUrl);

  // ---- Mis ausencias ----
  List<Ausencia> misAusencias = [];
  bool cargandoMias = false;
  String? errorMias;

  // ---- Bandeja ----
  List<Ausencia> bandeja = [];
  EstadoAusencia? filtroBandeja = EstadoAusencia.pendiente;
  bool cargandoBandeja = false;
  String? errorBandeja;

  Future<void> cargarMias() async {
    cargandoMias = true;
    errorMias = null;
    notifyListeners();
    try {
      misAusencias = await _servicio.listarDeEmpleado(_ajustes.empleadoId);
    } on ApiException catch (e) {
      errorMias = e.message;
    } finally {
      cargandoMias = false;
      notifyListeners();
    }
  }

  Future<void> cargarBandeja([EstadoAusencia? estado]) async {
    filtroBandeja = estado;
    cargandoBandeja = true;
    errorBandeja = null;
    notifyListeners();
    try {
      bandeja = await _servicio.bandeja(estado: estado);
    } on ApiException catch (e) {
      errorBandeja = e.message;
    } finally {
      cargandoBandeja = false;
      notifyListeners();
    }
  }

  /// Lanza ApiException si la API rechaza la solicitud (la pantalla muestra el mensaje).
  Future<Ausencia> solicitar(SolicitudAusencia solicitud) async {
    final creada = await _servicio.solicitar(_ajustes.empleadoId, solicitud);
    misAusencias = [creada, ...misAusencias];
    notifyListeners();
    return creada;
  }

  Future<Ausencia> aprobar(int id) => _resolver(() => _servicio.aprobar(id));

  Future<Ausencia> rechazar(int id) => _resolver(() => _servicio.rechazar(id));

  Future<Ausencia> _resolver(Future<Ausencia> Function() accion) async {
    final resuelta = await accion();
    await cargarBandeja(filtroBandeja); // refresca la lista con el estado nuevo
    return resuelta;
  }
}
