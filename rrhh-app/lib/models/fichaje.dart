/// Modelo del paquete B (Fichajes). Copia el contrato docs/openapi.yaml.
library;

const List<String> diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

/// Un fichaje tal como lo devuelve la API (FichajeResponse).
class Fichaje {
  final int id;
  final int empleadoId;
  final DateTime fecha;

  /// Llegan como "08:00:00".
  final String horaEntrada;

  /// Null mientras el fichaje sigue abierto.
  final String? horaSalida;
  final double horasTrabajadas;

  const Fichaje({
    required this.id,
    required this.empleadoId,
    required this.fecha,
    required this.horaEntrada,
    required this.horaSalida,
    required this.horasTrabajadas,
  });

  bool get abierto => horaSalida == null;

  factory Fichaje.fromJson(Map<String, dynamic> json) {
    return Fichaje(
      id: json['id'] as int,
      empleadoId: json['empleadoId'] as int,
      fecha: DateTime.parse(json['fecha'] as String),
      horaEntrada: json['horaEntrada'] as String,
      horaSalida: json['horaSalida'] as String?,
      horasTrabajadas: (json['horasTrabajadas'] as num).toDouble(),
    );
  }
}

/// 08:00:00 -> 08:00
String horaCorta(String hora) => hora.length >= 5 ? hora.substring(0, 5) : hora;
