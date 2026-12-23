/// Modelos del paquete A (Empleados y departamentos). Copian el contrato docs/openapi.yaml.
library;

import 'ausencia.dart' show fechaIso;

enum RolEmpleado {
  comercial('COMERCIAL', 'Comercial'),
  almacen('ALMACEN', 'Almacén'),
  compras('COMPRAS', 'Compras'),
  administracion('ADMINISTRACION', 'Administración'),
  rrhh('RRHH', 'RRHH'),
  direccion('DIRECCION', 'Dirección');

  const RolEmpleado(this.api, this.etiqueta);

  /// Valor que viaja en el JSON.
  final String api;

  /// Texto que ve el usuario.
  final String etiqueta;

  static RolEmpleado desdeApi(String valor) =>
      RolEmpleado.values.firstWhere((r) => r.api == valor);
}

/// Un departamento tal como lo devuelve la API (DepartamentoResponse).
class Departamento {
  final int id;
  final String nombre;
  final int? responsableId;

  const Departamento({required this.id, required this.nombre, this.responsableId});

  factory Departamento.fromJson(Map<String, dynamic> json) => Departamento(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        responsableId: json['responsableId'] as int?,
      );
}

/// Un empleado tal como lo devuelve la API (EmpleadoResponse).
class Empleado {
  final int id;
  final String dni;
  final String nombre;
  final String apellidos;
  final String? email;
  final String? telefono;
  final String? puesto;
  final RolEmpleado rol;
  final DateTime? fechaAlta;
  final double? salarioBrutoAnual;
  final double? porcentajeIrpf;
  final int diasVacacionesAnuales;
  final bool activo;
  final int? departamentoId;
  final String? departamentoNombre;

  const Empleado({
    required this.id,
    required this.dni,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.telefono,
    required this.puesto,
    required this.rol,
    required this.fechaAlta,
    required this.salarioBrutoAnual,
    required this.porcentajeIrpf,
    required this.diasVacacionesAnuales,
    required this.activo,
    required this.departamentoId,
    required this.departamentoNombre,
  });

  String get nombreCompleto => '$nombre $apellidos';

  factory Empleado.fromJson(Map<String, dynamic> json) {
    return Empleado(
      id: json['id'] as int,
      dni: json['dni'] as String,
      nombre: json['nombre'] as String,
      apellidos: json['apellidos'] as String,
      email: json['email'] as String?,
      telefono: json['telefono'] as String?,
      puesto: json['puesto'] as String?,
      rol: RolEmpleado.desdeApi(json['rol'] as String),
      fechaAlta: json['fechaAlta'] == null ? null : DateTime.parse(json['fechaAlta'] as String),
      salarioBrutoAnual: (json['salarioBrutoAnual'] as num?)?.toDouble(),
      porcentajeIrpf: (json['porcentajeIrpf'] as num?)?.toDouble(),
      diasVacacionesAnuales: json['diasVacacionesAnuales'] as int,
      activo: json['activo'] as bool,
      departamentoId: json['departamentoId'] as int?,
      departamentoNombre: json['departamentoNombre'] as String?,
    );
  }
}

/// Lo que se envía para crear o modificar un empleado (EmpleadoRequest).
///
/// Ojo: el PUT del backend reemplaza el empleado entero, así que al editar hay
/// que volver a mandar los campos que no se tocan (salario, IRPF, vacaciones...).
class DatosEmpleado {
  final String dni;
  final String nombre;
  final String apellidos;
  final String? email;
  final String? telefono;
  final String? puesto;
  final RolEmpleado rol;
  final DateTime? fechaAlta;
  final double? salarioBrutoAnual;
  final double? porcentajeIrpf;
  final int? diasVacacionesAnuales;
  final bool? activo;
  final int? departamentoId;

  const DatosEmpleado({
    required this.dni,
    required this.nombre,
    required this.apellidos,
    this.email,
    this.telefono,
    this.puesto,
    required this.rol,
    this.fechaAlta,
    this.salarioBrutoAnual,
    this.porcentajeIrpf,
    this.diasVacacionesAnuales,
    this.activo,
    this.departamentoId,
  });

  Map<String, dynamic> toJson() => {
        'dni': dni.trim().toUpperCase(),
        'nombre': nombre.trim(),
        'apellidos': apellidos.trim(),
        if (_hay(email)) 'email': email!.trim(),
        if (_hay(telefono)) 'telefono': telefono!.trim(),
        if (_hay(puesto)) 'puesto': puesto!.trim(),
        'rol': rol.api,
        if (fechaAlta != null) 'fechaAlta': fechaIso(fechaAlta!),
        if (salarioBrutoAnual != null) 'salarioBrutoAnual': salarioBrutoAnual,
        if (porcentajeIrpf != null) 'porcentajeIrpf': porcentajeIrpf,
        if (diasVacacionesAnuales != null) 'diasVacacionesAnuales': diasVacacionesAnuales,
        if (activo != null) 'activo': activo,
        if (departamentoId != null) 'departamentoId': departamentoId,
      };
}

bool _hay(String? texto) => texto != null && texto.trim().isNotEmpty;

/// Misma regla que el backend: 8 dígitos y la letra de control (resto entre 23).
bool dniValido(String dni) {
  final d = dni.trim().toUpperCase();
  if (!RegExp(r'^\d{8}[A-Z]$').hasMatch(d)) return false;
  const letras = 'TRWAGMYFPDXBNJZSQVHLCKE';
  return letras[int.parse(d.substring(0, 8)) % 23] == d[8];
}
