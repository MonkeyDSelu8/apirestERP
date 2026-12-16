/// Formato común de GET /api/estadisticas
class Estadisticas {
  final String modulo;
  final List<Kpi> kpis;
  final List<Serie> series;

  const Estadisticas({required this.modulo, required this.kpis, required this.series});

  factory Estadisticas.fromJson(Map<String, dynamic> json) => Estadisticas(
        modulo: json['modulo'] as String,
        kpis: (json['kpis'] as List).map((e) => Kpi.fromJson(e as Map<String, dynamic>)).toList(),
        series: (json['series'] as List).map((e) => Serie.fromJson(e as Map<String, dynamic>)).toList(),
      );

  /// Busca una serie por su nombre (por ejemplo 'plantillaPorRol'); null si no existe.
  Serie? serie(String nombre) {
    for (final s in series) {
      if (s.nombre == nombre) return s;
    }
    return null;
  }
}

class Kpi {
  final String clave;
  final String etiqueta;
  final double valor;
  final String unidad;

  const Kpi({required this.clave, required this.etiqueta, required this.valor, required this.unidad});

  factory Kpi.fromJson(Map<String, dynamic> json) => Kpi(
        clave: json['clave'] as String,
        etiqueta: json['etiqueta'] as String,
        valor: (json['valor'] as num).toDouble(),
        unidad: (json['unidad'] ?? '') as String,
      );
}

class Serie {
  final String nombre;
  final String etiqueta;
  final List<Punto> puntos;

  const Serie({required this.nombre, required this.etiqueta, required this.puntos});

  factory Serie.fromJson(Map<String, dynamic> json) => Serie(
        nombre: json['nombre'] as String,
        etiqueta: json['etiqueta'] as String,
        puntos: (json['puntos'] as List).map((e) => Punto.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Punto {
  final String etiqueta;
  final double valor;

  const Punto({required this.etiqueta, required this.valor});

  factory Punto.fromJson(Map<String, dynamic> json) =>
      Punto(etiqueta: json['etiqueta'] as String, valor: (json['valor'] as num).toDouble());
}