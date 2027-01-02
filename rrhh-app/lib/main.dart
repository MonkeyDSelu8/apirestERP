import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/ajustes_provider.dart';
import 'providers/ausencias_provider.dart';
import 'screens/home_screen.dart';
import 'providers/nominas_provider.dart';
import 'providers/empleados_provider.dart';
import 'providers/fichajes_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ajustes = AjustesProvider();
  await ajustes.cargar(); // URL y empleado guardados la ultima vez
  runApp(RrhhApp(ajustes: ajustes));
}

class RrhhApp extends StatelessWidget {
  final AjustesProvider ajustes;

  const RrhhApp({super.key, required this.ajustes});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ajustes),
        ChangeNotifierProvider(create: (_) => AusenciasProvider(ajustes)),
        ChangeNotifierProvider(create: (_) => NominasProvider(ajustes)),
        ChangeNotifierProvider(create: (_) => EmpleadosProvider(ajustes)),
        ChangeNotifierProvider(create: (_) => FichajesProvider(ajustes)),
      ],
      child: MaterialApp(
        title: 'RRHH Meseta',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
        // Calendario y textos del sistema en espanol (lunes como primer dia, nombres de meses...)
        locale: const Locale('es', 'ES'),
        supportedLocales: const [Locale('es', 'ES')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeScreen(),
      ),
    );
  }
}
