import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ausencia.dart';
import 'api_exception.dart';

/// Cliente HTTP de los endpoints de ausencias (paquete C).
/// Es la unica clase de la app que sabe las URLs de ausencias.
class AusenciaService {
  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 10);

  AusenciaService(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();

  /// GET /empleados/{id}/ausencias
  Future<List<Ausencia>> listarDeEmpleado(int empleadoId) async {
    final datos = await _enviar(() => _client.get(_uri('/empleados/$empleadoId/ausencias')));
    return _lista(datos);
  }

  /// POST /empleados/{id}/ausencias
  Future<Ausencia> solicitar(int empleadoId, SolicitudAusencia solicitud) async {
    final datos = await _enviar(() => _client.post(
          _uri('/empleados/$empleadoId/ausencias'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(solicitud.toJson()),
        ));
    return Ausencia.fromJson(datos as Map<String, dynamic>);
  }

  /// GET /ausencias?estado=  (sin estado = todas)
  Future<List<Ausencia>> bandeja({EstadoAusencia? estado}) async {
    final uri = _uri('/ausencias', estado == null ? null : {'estado': estado.api});
    return _lista(await _enviar(() => _client.get(uri)));
  }

  /// POST /ausencias/{id}/aprobar
  Future<Ausencia> aprobar(int id) async =>
      Ausencia.fromJson(await _enviar(() => _client.post(_uri('/ausencias/$id/aprobar'))) as Map<String, dynamic>);

  /// POST /ausencias/{id}/rechazar
  Future<Ausencia> rechazar(int id) async =>
      Ausencia.fromJson(await _enviar(() => _client.post(_uri('/ausencias/$id/rechazar'))) as Map<String, dynamic>);

  // ---------------- ayudantes ----------------

  Uri _uri(String ruta, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$base$ruta').replace(queryParameters: query);
  }

  List<Ausencia> _lista(dynamic datos) =>
      (datos as List).map((e) => Ausencia.fromJson(e as Map<String, dynamic>)).toList();

  /// Hace la peticion y convierte cualquier fallo en ApiException con un mensaje claro.
  Future<dynamic> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response resp;
    try {
      resp = await peticion().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('El servidor tarda demasiado en responder. Inténtalo de nuevo.');
    } on http.ClientException {
      throw const ApiException('No se puede conectar con el servidor. Revisa la URL en Ajustes.');
    }

    // utf8.decode para que salgan bien las tildes y la ñ
    final texto = utf8.decode(resp.bodyBytes);
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return texto.isEmpty ? null : jsonDecode(texto);
    }
    throw ApiException(_mensajeDeError(texto, resp.statusCode), status: resp.statusCode);
  }

  /// Saca el "message" del formato de error comun; si no viene, pone uno generico.
  String _mensajeDeError(String texto, int status) {
    try {
      final json = jsonDecode(texto);
      if (json is Map && json['message'] is String && (json['message'] as String).isNotEmpty) {
        return json['message'] as String;
      }
    } on FormatException {
      // la respuesta no era JSON
    }
    return switch (status) {
      404 => 'No se ha encontrado lo que buscas.',
      503 => 'El servicio no está disponible en este momento.',
      _ => 'Error inesperado del servidor ($status).',
    };
  }
}
