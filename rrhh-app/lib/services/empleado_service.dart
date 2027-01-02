import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/empleado.dart';
import 'api_exception.dart';

/// Cliente HTTP de empleados y departamentos (paquete A).
class EmpleadoService {
  final String baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 10);

  EmpleadoService(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  /// GET /empleados?rol=&departamentoId=&activo=
  Future<List<Empleado>> listar({
    RolEmpleado? rol,
    int? departamentoId,
    bool? activo,
  }) async {
    final query = <String, String>{
      if (rol != null) 'rol': rol.api,
      if (departamentoId != null) 'departamentoId': '$departamentoId',
      if (activo != null) 'activo': '$activo',
    };

    final datos = await _enviar(
      () => _client.get(
        _uri('/empleados', query.isEmpty ? null : query),
      ),
    );

    return (datos as List)
        .map((e) => Empleado.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /empleados/{id}
  Future<Empleado> obtener(int id) async {
    final datos = await _enviar(
      () => _client.get(_uri('/empleados/$id')),
    );

    return Empleado.fromJson(datos as Map<String, dynamic>);
  }

  /// POST /empleados
  Future<Empleado> crear(DatosEmpleado datos) async {
    final respuesta = await _enviar(
      () => _client.post(
        _uri('/empleados'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(datos.toJson()),
      ),
    );

    return Empleado.fromJson(respuesta as Map<String, dynamic>);
  }

  /// PUT /empleados/{id}
  Future<Empleado> actualizar(int id, DatosEmpleado datos) async {
    final respuesta = await _enviar(
      () => _client.put(
        _uri('/empleados/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(datos.toJson()),
      ),
    );

    return Empleado.fromJson(respuesta as Map<String, dynamic>);
  }

  /// DELETE /empleados/{id}
  Future<void> darDeBaja(int id) async {
    await _enviar(
      () => _client.delete(_uri('/empleados/$id')),
    );
  }

  /// GET /departamentos
  Future<List<Departamento>> departamentos() async {
    final datos = await _enviar(
      () => _client.get(_uri('/departamentos')),
    );

    return (datos as List)
        .map((e) => Departamento.fromJson(e as Map<String, dynamic>))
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
