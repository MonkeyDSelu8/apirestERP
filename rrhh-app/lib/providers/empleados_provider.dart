import 'package:flutter/foundation.dart';

import '../models/empleado.dart';
import '../services/api_exception.dart';
import '../services/empleado_service.dart';
import 'ajustes_provider.dart';

/// Estado de las pantallas de empleados: lista, filtros, búsqueda, si está cargando y el último error.
class EmpleadosProvider extends ChangeNotifier {
  final AjustesProvider _ajustes;
  final EmpleadoService Function(String baseUrl) _crearServicio;

  EmpleadosProvider(this._ajustes, {EmpleadoService Function(String baseUrl)? crearServicio})
      : _crearServicio = crearServicio ?? EmpleadoService.new;

  // Se crea con la URL actual: si se cambia en Ajustes, la siguiente llamada ya la usa
  EmpleadoService get _servicio => _crearServicio(_ajustes.apiBaseUrl);

  List<Empleado> empleados = [];
  List<Departamento> departamentos = [];
  RolEmpleado? filtroRol;
  bool incluirBajas = false;
  String busqueda = '';
  bool cargando = false;
  String? error;

  /// El backend filtra por rol y estado; la búsqueda por nombre o DNI se hace aquí.
  List<Empleado> get visibles {
    final texto = busqueda.trim().toLowerCase();
    if (texto.isEmpty) return empleados;
    return empleados
        .where((e) => e.nombreCompleto.toLowerCase().contains(texto) || e.dni.toLowerCase().contains(texto))
        .toList();
  }

  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      empleados = await _servicio.listar(rol: filtroRol, activo: incluirBajas ? null : true);
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  /// Si falla se queda la lista vacía: el formulario deja elegir "Sin departamento".
  Future<void> cargarDepartamentos() async {
    try {
      departamentos = await _servicio.departamentos();
    } on ApiException {
      departamentos = [];
    }
    notifyListeners();
  }

  void buscar(String texto) {
    busqueda = texto;
    notifyListeners();
  }

  void filtrarPorRol(RolEmpleado? rol) {
    filtroRol = rol;
    cargar();
  }

  void cambiarIncluirBajas(bool valor) {
    incluirBajas = valor;
    cargar();
  }

  /// Lanzan ApiException si la API rechaza la petición (la pantalla muestra el mensaje).
  Future<Empleado> crear(DatosEmpleado datos) async {
    final creado = await _servicio.crear(datos);
    await cargar();
    return creado;
  }

  Future<Empleado> actualizar(int id, DatosEmpleado datos) async {
    final guardado = await _servicio.actualizar(id, datos);
    await cargar();
    return guardado;
  }

  Future<void> darDeBaja(int id) async {
    await _servicio.darDeBaja(id);
    await cargar();
  }
}
