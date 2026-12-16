import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:rrhh_app/providers/ajustes_provider.dart';
import 'package:rrhh_app/providers/ausencias_provider.dart';
import 'package:rrhh_app/screens/home_screen.dart';
import 'package:rrhh_app/services/ausencia_service.dart';

import 'ausencia_service_test.dart' show ausenciaJson, respuestaJson;

/// Monta la app con una API "de mentira" que responde segun la URL.
Widget appConApiFalsa() {
  final api = MockClient((req) async {
    final ruta = req.url.path;
    if (req.method == 'GET' && ruta.endsWith('/empleados/2/ausencias')) {
      return respuestaJson([ausenciaJson(estado: 'APROBADA', fechaResolucion: '2026-07-02T09:00:00')], 200);
    }
    if (req.method == 'GET' && ruta.endsWith('/ausencias')) {
      return respuestaJson([ausenciaJson()], 200);
    }
    if (req.method == 'POST' && ruta.endsWith('/aprobar')) {
      return respuestaJson({
        'timestamp': '2026-12-12T10:00:00',
        'status': 409,
        'error': 'Conflict',
        'message': 'No se puede aprobar la ausencia 100: ya está RECHAZADA',
        'path': ruta,
      }, 409);
    }
    return respuestaJson({'message': 'no esperado'}, 500);
  });

  final ajustes = AjustesProvider();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: ajustes),
      ChangeNotifierProvider(
          create: (_) => AusenciasProvider(ajustes, crearServicio: (url) => AusenciaService(url, client: api))),
    ],
    child: const MaterialApp(
      locale: Locale('es', 'ES'),
      supportedLocales: [Locale('es', 'ES')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('Mis ausencias muestra las ausencias del empleado', (tester) async {
    await tester.pumpWidget(appConApiFalsa());
    await tester.pumpAndSettle();

    expect(find.text('Vacaciones'), findsOneWidget);
    expect(find.text('Aprobada'), findsOneWidget);
    expect(find.textContaining('03/08/2026'), findsOneWidget);
  });

  testWidgets('El formulario no deja enviar sin fechas', (tester) async {
    await tester.pumpWidget(appConApiFalsa());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Solicitar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar solicitud'));
    await tester.pumpAndSettle();

    expect(find.text('Elige el primer día'), findsOneWidget);
    expect(find.text('Elige el último día'), findsOneWidget);
  });

  testWidgets('La bandeja muestra el error del backend en un SnackBar', (tester) async {
    await tester.pumpWidget(appConApiFalsa());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bandeja'));
    await tester.pumpAndSettle();
    expect(find.text('Lucía Pardo Martín'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Aprobar'));
    await tester.pumpAndSettle();

    expect(find.text('No se puede aprobar la ausencia 100: ya está RECHAZADA'), findsOneWidget);
  });
}
