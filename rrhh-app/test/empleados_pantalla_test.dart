import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:rrhh_app/providers/ajustes_provider.dart';
import 'package:rrhh_app/providers/empleados_provider.dart';
import 'package:rrhh_app/screens/empleados/empleados_screen.dart';
import 'package:rrhh_app/services/empleado_service.dart';

import 'empleado_service_test.dart' show empleadoJson, respuesta;

/// Monta el directorio con una API "de mentira".
Widget directorioConApiFalsa({bool fallar = false}) {
  final api = MockClient((req) async {
    final ruta = req.url.path;
    if (req.method == 'GET' && ruta.endsWith('/empleados')) {
      if (fallar) {
        return respuesta({'message': 'El servicio no está disponible en este momento.'}, 503);
      }
      return respuesta([
        empleadoJson(),
        empleadoJson(id: 3, nombre: 'Diego', apellidos: 'Sanz Ortega'),
      ], 200);
    }
    if (req.method == 'GET' && ruta.endsWith('/departamentos')) {
      return respuesta([
        {'id': 2, 'nombre': 'Comercial', 'responsableId': 2},
      ], 200);
    }
    return respuesta({'message': 'no esperado'}, 500);
  });

  final ajustes = AjustesProvider();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: ajustes),
      ChangeNotifierProvider(
        create: (_) => EmpleadosProvider(ajustes, crearServicio: (url) => EmpleadoService(url, client: api)),
      ),
    ],
    child: const MaterialApp(home: EmpleadosScreen()),
  );
}

void main() {
  testWidgets('El directorio muestra los empleados', (tester) async {
    await tester.pumpWidget(directorioConApiFalsa());
    await tester.pumpAndSettle();

    expect(find.text('Lucía Pardo Martín'), findsOneWidget);
    expect(find.text('Diego Sanz Ortega'), findsOneWidget);
  });

  testWidgets('La búsqueda filtra por nombre', (tester) async {
    await tester.pumpWidget(directorioConApiFalsa());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'diego');
    await tester.pump();

    expect(find.text('Diego Sanz Ortega'), findsOneWidget);
    expect(find.text('Lucía Pardo Martín'), findsNothing);
  });

  testWidgets('Si la API falla se ve el mensaje del backend y se puede reintentar', (tester) async {
    await tester.pumpWidget(directorioConApiFalsa(fallar: true));
    await tester.pumpAndSettle();

    expect(find.text('El servicio no está disponible en este momento.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
