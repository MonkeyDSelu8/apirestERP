import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// Ajustes de la app que se guardan en el movil: URL de la API y empleado actual.
class AjustesProvider extends ChangeNotifier {
  static const _claveUrl = 'apiBaseUrl';
  static const _claveEmpleado = 'empleadoId';

  String _apiBaseUrl = apiBaseUrlPorDefecto;
  int _empleadoId = empleadoIdPorDefecto;

  String get apiBaseUrl => _apiBaseUrl;
  int get empleadoId => _empleadoId;

  /// Lee lo guardado la ultima vez (si no hay nada, se quedan los valores por defecto).
  Future<void> cargar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiBaseUrl = prefs.getString(_claveUrl) ?? apiBaseUrlPorDefecto;
      _empleadoId = prefs.getInt(_claveEmpleado) ?? empleadoIdPorDefecto;
    } catch (_) {
      // Si el almacenamiento falla, la app sigue con los valores por defecto
    }
    notifyListeners();
  }

  Future<void> guardar({required String apiBaseUrl, required int empleadoId}) async {
    _apiBaseUrl = apiBaseUrl.trim();
    _empleadoId = empleadoId;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_claveUrl, _apiBaseUrl);
      await prefs.setInt(_claveEmpleado, _empleadoId);
    } catch (_) {
      // Se usan igualmente durante esta sesion
    }
  }
}
