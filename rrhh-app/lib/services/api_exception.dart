/// Error que viene de la API (o de no poder conectar con ella).
/// [message] es el texto que se le ensena al usuario en un SnackBar.
class ApiException implements Exception {
  final String message;

  /// Codigo HTTP (400, 404, 409, 503...). Null si ni siquiera hubo respuesta.
  final int? status;

  const ApiException(this.message, {this.status});

  @override
  String toString() => message;
}
