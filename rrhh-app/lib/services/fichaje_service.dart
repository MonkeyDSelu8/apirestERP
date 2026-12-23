import 'package:http/http.dart' as http;

import '../models/ausencia.dart' show fechaIso;
import '../models/fichaje.dart';
import 'api_cliente.dart';

/// Cliente HTTP de los endpoints de fichajes (paquete B).
class FichajeService {
  final ApiCliente _api;

  FichajeService(String baseUrl, {http.Client? client}) : _api = ApiCliente(baseUrl, client: client);

  /// POST /empleados/{id}/fichajes/entrada
  Future<Fichaje> ficharEntrada(int empleadoId) async =>
      Fichaje.fromJson(await _api.post('/empleados/$empleadoId/fichajes/entrada') as Map<String, dynamic>);

  /// POST /empleados/{id}/fichajes/salida
  Future<Fichaje> ficharSalida(int empleadoId) async =>
      Fichaje.fromJson(await _api.post('/empleados/$empleadoId/fichajes/salida') as Map<String, dynamic>);

  /// GET /empleados/{id}/fichajes?desde=&hasta=  (más recientes primero)
  Future<List<Fichaje>> historial(int empleadoId, {DateTime? desde, DateTime? hasta}) async {
    final query = <String, String>{
      if (desde != null) 'desde': fechaIso(desde),
      if (hasta != null) 'hasta': fechaIso(hasta),
    };
    final datos = await _api.get('/empleados/$empleadoId/fichajes', query);
    return (datos as List).map((e) => Fichaje.fromJson(e as Map<String, dynamic>)).toList();
  }
}
