/// URL por defecto de la API de rrhh-service.
///
/// Se puede cambiar al compilar:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8085/api
/// y tambien desde la pantalla de Ajustes de la app.
const String apiBaseUrlPorDefecto = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8085/api',
);

/// Empleado que usa la app mientras no haya inicio de sesion (2 = Lucia, datos semilla).
const int empleadoIdPorDefecto = 2;
