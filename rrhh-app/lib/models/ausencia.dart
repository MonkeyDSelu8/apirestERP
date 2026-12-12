/// Modelos del paquete C (Ausencias). Copian el contrato docs/openapi.yaml.
library;

enum TipoAusencia {
  vacaciones('VACACIONES', 'Vacaciones'),
  bajaMedica('BAJA_MEDICA', 'Baja médica'),
  permiso('PERMISO', 'Permiso'),
  otro('OTRO', 'Otro');

  const TipoAusencia(this.api, this.etiqueta);

  /// Valor que viaja en el JSON.
  final String api;

  /// Texto que ve el usuario.
  final String etiqueta;

  static TipoAusencia desdeApi(String valor) =>
      TipoAusencia.values.firstWhere((t) => t.api == valor);
}

enum EstadoAusencia {
  pendiente('PENDIENTE', 'Pendiente'),
  aprobada('APROBADA', 'Aprobada'),
  rechazada('RECHAZADA', 'Rechazada');

  const EstadoAusencia(this.api, this.etiqueta);

  final String api;
  final String etiqueta;

  static EstadoAusencia desdeApi(String valor) =>
      EstadoAusencia.values.firstWhere((e) => e.api == valor);
}

/// Una ausencia tal como la devuelve la API (AusenciaResponse).
class Ausencia {
  final int id;
  final int empleadoId;
  final String empleadoNombre;
  final TipoAusencia tipo;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final int dias;
  final EstadoAusencia estado;
  final String? motivo;
  final DateTime fechaSolicitud;
  final DateTime? fechaResolucion;

  const Ausencia({
    required this.id,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.dias,
    required this.estado,
    required this.motivo,
    required this.fechaSolicitud,
    required this.fechaResolucion,
  });

  factory Ausencia.fromJson(Map<String, dynamic> json) {
    return Ausencia(
      id: json['id'] as int,
      empleadoId: json['empleadoId'] as int,
      empleadoNombre: json['empleadoNombre'] as String,
      tipo: TipoAusencia.desdeApi(json['tipo'] as String),
      fechaInicio: DateTime.parse(json['fechaInicio'] as String),
      fechaFin: DateTime.parse(json['fechaFin'] as String),
      dias: json['dias'] as int,
      estado: EstadoAusencia.desdeApi(json['estado'] as String),
      motivo: json['motivo'] as String?,
      fechaSolicitud: DateTime.parse(json['fechaSolicitud'] as String),
      fechaResolucion: json['fechaResolucion'] == null
          ? null
          : DateTime.parse(json['fechaResolucion'] as String),
    );
  }
}

/// Lo que se envia para pedir una ausencia (AusenciaRequest).
class SolicitudAusencia {
  final TipoAusencia tipo;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final String? motivo;

  const SolicitudAusencia({
    required this.tipo,
    required this.fechaInicio,
    required this.fechaFin,
    this.motivo,
  });

  Map<String, dynamic> toJson() => {
        'tipo': tipo.api,
        'fechaInicio': fechaIso(fechaInicio),
        'fechaFin': fechaIso(fechaFin),
        if (motivo != null && motivo!.trim().isNotEmpty) 'motivo': motivo!.trim(),
      };
}

/// 2026-08-03 (formato que espera la API).
String fechaIso(DateTime f) =>
    '${f.year.toString().padLeft(4, '0')}-${_dos(f.month)}-${_dos(f.day)}';

/// 03/08/2026 (formato que ve el usuario).
String fechaCorta(DateTime f) => '${_dos(f.day)}/${_dos(f.month)}/${f.year}';

/// Dias naturales contando el primero y el ultimo, igual que el backend.
int diasEntre(DateTime inicio, DateTime fin) =>
    DateTime.utc(fin.year, fin.month, fin.day)
        .difference(DateTime.utc(inicio.year, inicio.month, inicio.day))
        .inDays +
    1;

String _dos(int n) => n.toString().padLeft(2, '0');
