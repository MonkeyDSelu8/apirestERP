import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/estadisticas.dart';
import '../models/nomina.dart';
import 'api_exception.dart';

/// Cliente HTTP de nóminas y estadísticas (paquete D).
class NominasService {
  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 10);

  NominasService(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();

  /// GET /nominas?mes=&anio=&empleadoId
  Future<List<Nomina>> listar({int? mes, int? anio, int? empleadoId}) async {
    final query = <String, String>{
      if (mes != null) 'mes': '$mes',
      if (anio != null) 'anio': '$anio',
      if (empleadoId != null) 'empleadoId': '$empleadoId',
    };
    final datos = await _enviar(() => _client.get(_uri('/nominas', query.isEmpty ? null : query)));
    return (datos as List).map((e) => Nomina.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /nominas/{id}
  Future<Nomina> detalle(int id) async {
    final datos = await _enviar(() => _client.get(_uri('/nominas/$id')));
    return Nomina.fromJson(datos as Map<String, dynamic>);
  }

  /// POST /nominas/generar  -> 201 con la lista creada 
  Future<List<Nomina>> generar(int mes, int anio) async {
    final datos = await _enviar(() => _client.post(
          _uri('/nominas/generar'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'mes': mes, 'anio': anio}),
        ));
    return (datos as List).map((e) => Nomina.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /estadisticas
  Future<Estadisticas> estadisticas() async {
    final datos = await _enviar(() => _client.get(_uri('/estadisticas')));
    return Estadisticas.fromJson(datos as Map<String, dynamic>);
  }

  // ---------------- ayudantes ----------------

  Uri _uri(String ruta, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$base$ruta').replace(queryParameters: query);
  }

  Future<dynamic> _enviar(Future<http.Response> Function() peticion) async {
    final http.Response resp;
    try {
      resp = await peticion().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('El servidor tarda demasiado en responder. Inténtalo de nuevo.');
    } on http.ClientException {
      throw const ApiException('No se puede conectar con el servidor. Revisa la URL en Ajustes.');
    }

    final texto = utf8.decode(resp.bodyBytes);
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return texto.isEmpty ? null : jsonDecode(texto);
    }
    throw ApiException(_mensajeDeError(texto, resp.statusCode), status: resp.statusCode);
  }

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