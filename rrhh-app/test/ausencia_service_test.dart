import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rrhh_app/models/ausencia.dart';
import 'package:rrhh_app/services/api_exception.dart';
import 'package:rrhh_app/services/ausencia_service.dart';

/// JSON como el que devuelve rrhh-service (AusenciaResponse).
Map<String, dynamic> ausenciaJson({String estado = 'PENDIENTE', String? fechaResolucion}) => {
      'id': 100,
      'empleadoId': 2,
      'empleadoNombre': 'Lucía Pardo Martín',
      'tipo': 'VACACIONES',
      'fechaInicio': '2026-08-03',
      'fechaFin': '2026-08-07',
      'dias': 5,
      'estado': estado,
      'motivo': null,
      'fechaSolicitud': '2026-07-01T10:30:00',
      'fechaResolucion': fechaResolucion,
    };

http.Response respuestaJson(Object cuerpo, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('Modelo Ausencia', () {
    test('lee el JSON del contrato', () {
      final a = Ausencia.fromJson(ausenciaJson());
      expect(a.tipo, TipoAusencia.vacaciones);
      expect(a.estado, EstadoAusencia.pendiente);
      expect(a.dias, 5);
      expect(a.fechaInicio, DateTime(2026, 8, 3));
      expect(a.fechaResolucion, isNull);
    });

    test('la solicitud se envia con fechas AAAA-MM-DD y sin motivo vacio', () {
      final json = SolicitudAusencia(
        tipo: TipoAusencia.bajaMedica,
        fechaInicio: DateTime(2026, 3, 1),
        fechaFin: DateTime(2026, 3, 9),
        motivo: '   ',
      ).toJson();
      expect(json, {'tipo': 'BAJA_MEDICA', 'fechaInicio': '2026-03-01', 'fechaFin': '2026-03-09'});
    });

    test('cuenta los dias igual que el backend (del 3 al 7 = 5)', () {
      expect(diasEntre(DateTime(2026, 8, 3), DateTime(2026, 8, 7)), 5);
      expect(diasEntre(DateTime(2026, 8, 3), DateTime(2026, 8, 3)), 1);
      // cambio de hora de octubre: sigue contando bien
      expect(diasEntre(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 3);
    });
  });

  group('AusenciaService', () {
    test('solicitar hace POST a la URL correcta y devuelve la ausencia', () async {
      late http.Request enviada;
      final servicio = AusenciaService('http://api.test/api', client: MockClient((req) async {
        enviada = req;
        return respuestaJson(ausenciaJson(), 201);
      }));

      final a = await servicio.solicitar(2, SolicitudAusencia(
        tipo: TipoAusencia.vacaciones,
        fechaInicio: DateTime(2026, 8, 3),
        fechaFin: DateTime(2026, 8, 7),
      ));

      expect(enviada.method, 'POST');
      expect(enviada.url.toString(), 'http://api.test/api/empleados/2/ausencias');
      expect(jsonDecode(enviada.body)['tipo'], 'VACACIONES');
      expect(a.empleadoNombre, 'Lucía Pardo Martín');
    });

    test('la bandeja manda el filtro ?estado=', () async {
      late Uri pedida;
      final servicio = AusenciaService('http://api.test/api', client: MockClient((req) async {
        pedida = req.url;
        return respuestaJson([ausenciaJson()], 200);
      }));

      final lista = await servicio.bandeja(estado: EstadoAusencia.pendiente);

      expect(pedida.toString(), 'http://api.test/api/ausencias?estado=PENDIENTE');
      expect(lista, hasLength(1));
    });

    test('un 409 se convierte en ApiException con el message del backend', () async {
      final servicio = AusenciaService('http://api.test/api', client: MockClient((_) async => respuestaJson({
            'timestamp': '2026-12-12T10:00:00',
            'status': 409,
            'error': 'Conflict',
            'message': 'Días de vacaciones insuficientes en 2026: disponibles 2, solicitados 5',
            'path': '/api/empleados/2/ausencias',
          }, 409)));

      expect(
        () => servicio.aprobar(100),
        throwsA(isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.message, 'message', contains('disponibles 2'))),
      );
    });

    test('si no hay conexion da un mensaje entendible', () async {
      final servicio = AusenciaService('http://api.test/api',
          client: MockClient((_) async => throw http.ClientException('sin red')));

      expect(
        () => servicio.listarDeEmpleado(2),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('No se puede conectar'))),
      );
    });
  });
}
