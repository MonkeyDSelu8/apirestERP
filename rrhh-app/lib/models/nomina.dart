/// Nómina de un empleado en un mes (respuesta de GET /api/nominas).
class Nomina {
  final int id;
  final int empleadoId;
  final String empleadoNombre;
  final int mes;
  final int anio;
  final double salarioBase;
  final double comisiones;
  final double cotizacionSS;
  final double retencionIrpf;
  final double liquido;

  const Nomina({
    required this.id,
    required this.empleadoId,
    required this.empleadoNombre,
    required this.mes,
    required this.anio,
    required this.salarioBase,
    required this.comisiones,
    required this.cotizacionSS,
    required this.retencionIrpf,
    required this.liquido,
  });

  factory Nomina.fromJson(Map<String, dynamic> json) => Nomina(
        id: json['id'] as int,
        empleadoId: json['empleadoId'] as int,
        empleadoNombre: json['empleadoNombre'] as String,
        mes: json['mes'] as int,
        anio: json['anio'] as int,
        salarioBase: (json['salarioBase'] as num).toDouble(),
        comisiones: (json['comisiones'] as num).toDouble(),
        cotizacionSS: (json['cotizacionSS'] as num).toDouble(),
        retencionIrpf: (json['retencionIrpf'] as num).toDouble(),
        liquido: (json['liquido'] as num).toDouble(),
      );

  /// Salario base + comisiones, antes de descuentos.
  double get devengado => salarioBase + comisiones;
}