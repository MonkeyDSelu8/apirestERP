import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ausencia.dart' show fechaIso;
import '../models/fichaje.dart';
import 'api_exception.dart';

/// Cliente HTTP de fichajes (paquete B).
class FichajeService {
  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 10);

  FichajeService(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  /// POST /empleados/{id}/fichajes/entrada
  Future<Fichaje> ficharEntrada(int empleadoId) async {
    final datos = await _enviar(
      () => _client.post(
        _uri('/empleados/$empleadoId/fichajes/entrada'),
      ),
    );

    return Fichaje.fromJson(datos as Map<String, dynamic>);
  }

  /// POST /empleados/{id}/fichajes/salida
  Future<Fichaje> ficharSalida(int empleadoId) async {
    final datos = await _enviar(
      () => _client.post(
        _uri('/empleados/$empleadoId/fichajes/salida'),
      ),
    );

    return Fichaje.fromJson(datos as Map<String, dynamic>);
  }

  /// GET /empleados/{id}/fichajes?desde=&hasta=
  Future<List<Fichaje>> historial(
    int empleadoId, {
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final query = <String, String>{
      if (desde != null) 'desde': fechaIso(desde),
      if (hasta != null) 'hasta': fechaIso(hasta),
    };

    final datos = await _enviar(
      () => _client.get(
        _uri(
          '/empleados/$empleadoId/fichajes',
          query.isEmpty ? null : query,
        ),
      ),
    );

    return (datos as List)
        .map((e) => Fichaje.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------------- ayudantes ----------------

  Uri _uri(String ruta, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    return Uri.parse('$base$ruta').replace(queryParameters: query);
  }

  Future<dynamic> _enviar(
      Future<http.Response> Function() peticion) async {
    final http.Response resp;

    try {
      resp = await peticion().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        'El servidor tarda demasiado en responder. Inténtalo de nuevo.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No se puede conectar con el servidor. Revisa la URL en Ajustes.',
      );
    }

    final texto = utf8.decode(resp.bodyBytes);

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return texto.isEmpty ? null : jsonDecode(texto);
    }

    throw ApiException(
      _mensajeDeError(texto, resp.statusCode),
      status: resp.statusCode,
    );
  }

  String _mensajeDeError(String texto, int status) {
    try {
      final json = jsonDecode(texto);

      if (json is Map &&
          json['message'] is String &&
          (json['message'] as String).isNotEmpty) {
        return json['message'] as String;
      }
    } on FormatException {
      // La respuesta no era JSON.
    }

    return switch (status) {
      404 => 'No se ha encontrado lo que buscas.',
      503 => 'El servicio no está disponible en este momento.',
      _ => 'Error inesperado del servidor ($status).',
    };
  }
}
