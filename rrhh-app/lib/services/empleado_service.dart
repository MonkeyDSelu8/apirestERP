import 'package:http/http.dart' as http;

import '../models/empleado.dart';
import 'api_cliente.dart';

/// Cliente HTTP de los endpoints de empleados y departamentos (paquete A).
class EmpleadoService {
  final ApiCliente _api;

  EmpleadoService(String baseUrl, {http.Client? client}) : _api = ApiCliente(baseUrl, client: client);

  /// GET /empleados?rol=&departamentoId=&activo=
  Future<List<Empleado>> listar({RolEmpleado? rol, int? departamentoId, bool? activo}) async {
    final query = <String, String>{
      if (rol != null) 'rol': rol.api,
      if (departamentoId != null) 'departamentoId': '$departamentoId',
      if (activo != null) 'activo': '$activo',
    };
    final datos = await _api.get('/empleados', query);
    return (datos as List).map((e) => Empleado.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /empleados/{id}
  Future<Empleado> obtener(int id) async =>
      Empleado.fromJson(await _api.get('/empleados/$id') as Map<String, dynamic>);

  /// POST /empleados
  Future<Empleado> crear(DatosEmpleado datos) async =>
      Empleado.fromJson(await _api.post('/empleados', datos.toJson()) as Map<String, dynamic>);

  /// PUT /empleados/{id}
  Future<Empleado> actualizar(int id, DatosEmpleado datos) async =>
      Empleado.fromJson(await _api.put('/empleados/$id', datos.toJson()) as Map<String, dynamic>);

  /// DELETE /empleados/{id}  (baja lógica: queda inactivo)
  Future<void> darDeBaja(int id) async {
    await _api.delete('/empleados/$id');
  }

  /// GET /departamentos
  Future<List<Departamento>> departamentos() async {
    final datos = await _api.get('/departamentos');
    return (datos as List).map((e) => Departamento.fromJson(e as Map<String, dynamic>)).toList();
  }
}
