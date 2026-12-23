import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rrhh_app/models/ausencia.dart' show fechaIso;
import 'package:rrhh_app/models/fichaje.dart';
import 'package:rrhh_app/providers/ajustes_provider.dart';
import 'package:rrhh_app/providers/fichajes_provider.dart';
import 'package:rrhh_app/services/api_exception.dart';
import 'package:rrhh_app/services/fichaje_service.dart';

/// JSON como el que devuelve rrhh-service (FichajeResponse).
Map<String, dynamic> fichajeJson({String fecha = '2026-11-17', String? salida, double horas = 0}) => {
      'id': 1,
      'empleadoId': 2,
      'fecha': fecha,
      'horaEntrada': '08:00:00',
      'horaSalida': salida,
      'horasTrabajadas': horas,
    };

http.Response respuesta(Object cuerpo, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('Modelo Fichaje', () {
    test('lee un fichaje abierto', () {
      final f = Fichaje.fromJson(fichajeJson());
      expect(f.abierto, isTrue);
      expect(f.fecha, DateTime(2026, 11, 17));
      expect(f.horasTrabajadas, 0.0);
    });

    test('lee un fichaje cerrado y acorta la hora', () {
      final f = Fichaje.fromJson(fichajeJson(salida: '16:30:00', horas: 8.5));
      expect(f.abierto, isFalse);
      expect(horaCorta(f.horaEntrada), '08:00');
      expect(f.horasTrabajadas, 8.5);
    });
  });

  group('FichajeService', () {
    test('ficharEntrada hace POST a la URL correcta', () async {
      late http.Request enviada;
      final servicio = FichajeService('http://api.test/api', client: MockClient((req) async {
        enviada = req;
        return respuesta(fichajeJson(), 201);
      }));

      final f = await servicio.ficharEntrada(2);

      expect(enviada.method, 'POST');
      expect(enviada.url.toString(), 'http://api.test/api/empleados/2/fichajes/entrada');
      expect(f.abierto, isTrue);
    });

    test('el historial manda desde y hasta', () async {
      late Uri pedida;
      final servicio = FichajeService('http://api.test/api', client: MockClient((req) async {
        pedida = req.url;
        return respuesta([fichajeJson()], 200);
      }));

      final lista = await servicio.historial(2, desde: DateTime(2026, 11, 16), hasta: DateTime(2026, 11, 22));

      expect(pedida.toString(), 'http://api.test/api/empleados/2/fichajes?desde=2026-11-16&hasta=2026-11-22');
      expect(lista, hasLength(1));
    });

    test('un 409 se convierte en ApiException con el message del backend', () async {
      final servicio = FichajeService('http://api.test/api', client: MockClient((_) async => respuesta({
            'timestamp': '2026-12-16T10:00:00',
            'status': 409,
            'error': 'Conflict',
            'message': 'No se puede fichar la entrada: ya hay una entrada sin salida hoy',
            'path': '/api/empleados/2/fichajes/entrada',
          }, 409)));

      expect(
        () => servicio.ficharEntrada(2),
        throwsA(isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.message, 'message', contains('ya hay una entrada'))),
      );
    });
  });

  group('FichajesProvider', () {
    test('sabe si hay una entrada abierta hoy y suma las horas', () async {
      final hoy = fechaIso(DateTime.now());
      final cliente = MockClient((_) async => respuesta([
            fichajeJson(fecha: hoy),
            fichajeJson(fecha: '2026-01-05', salida: '16:30:00', horas: 8.5),
            fichajeJson(fecha: '2026-01-06', salida: '16:00:00', horas: 8),
          ], 200));
      final provider = FichajesProvider(
        AjustesProvider(),
        crearServicio: (url) => FichajeService(url, client: cliente),
      );

      await provider.cargar();

      expect(provider.semana, hasLength(3));
      expect(provider.abierto, isNotNull);
      expect(provider.totalHoras, 16.5);
    });
  });
}
