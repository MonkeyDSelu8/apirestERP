import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rrhh_app/models/empleado.dart';
import 'package:rrhh_app/services/api_exception.dart';
import 'package:rrhh_app/services/empleado_service.dart';

/// JSON como el que devuelve rrhh-service (EmpleadoResponse).
Map<String, dynamic> empleadoJson({
  int id = 2,
  String nombre = 'Lucía',
  String apellidos = 'Pardo Martín',
  bool activo = true,
}) =>
    {
      'id': id,
      'dni': '22222222J',
      'nombre': nombre,
      'apellidos': apellidos,
      'email': 'lucia.pardo@meseta.es',
      'telefono': null,
      'puesto': 'Comercial',
      'rol': 'COMERCIAL',
      'fechaAlta': '2021-03-01',
      'salarioBrutoAnual': 30000,
      'porcentajeIrpf': 15.5,
      'diasVacacionesAnuales': 22,
      'activo': activo,
      'departamentoId': 2,
      'departamentoNombre': 'Comercial',
    };

http.Response respuesta(Object? cuerpo, int status) => http.Response.bytes(
      utf8.encode(cuerpo == null ? '' : jsonEncode(cuerpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  group('Modelo Empleado', () {
    test('lee el JSON del contrato', () {
      final e = Empleado.fromJson(empleadoJson());
      expect(e.nombreCompleto, 'Lucía Pardo Martín');
      expect(e.rol, RolEmpleado.comercial);
      expect(e.salarioBrutoAnual, 30000.0);
      expect(e.telefono, isNull);
      expect(e.fechaAlta, DateTime(2021, 3, 1));
      expect(e.departamentoNombre, 'Comercial');
    });

    test('el DNI se valida con la letra de control', () {
      expect(dniValido('12345678Z'), isTrue);
      expect(dniValido('12345678z'), isTrue);
      expect(dniValido('12345678A'), isFalse);
      expect(dniValido('1234567Z'), isFalse);
    });

    test('la petición va con el DNI en mayúsculas y sin campos vacíos', () {
      final json = const DatosEmpleado(
        dni: ' 12345678z ',
        nombre: ' Ana ',
        apellidos: 'López',
        email: '  ',
        rol: RolEmpleado.rrhh,
      ).toJson();
      expect(json['dni'], '12345678Z');
      expect(json['nombre'], 'Ana');
      expect(json.containsKey('email'), isFalse);
      expect(json['rol'], 'RRHH');
    });
  });

  group('EmpleadoService', () {
    test('listar manda los filtros en la URL', () async {
      late Uri pedida;
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((req) async {
        pedida = req.url;
        return respuesta([empleadoJson()], 200);
      }));

      final lista = await servicio.listar(rol: RolEmpleado.comercial, activo: true);

      expect(pedida.toString(), 'http://api.test/api/empleados?rol=COMERCIAL&activo=true');
      expect(lista, hasLength(1));
    });

    test('sin filtros la URL no lleva interrogante', () async {
      late Uri pedida;
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((req) async {
        pedida = req.url;
        return respuesta([], 200);
      }));

      await servicio.listar();

      expect(pedida.toString(), 'http://api.test/api/empleados');
    });

    test('crear hace POST y devuelve el empleado', () async {
      late http.Request enviada;
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((req) async {
        enviada = req;
        return respuesta(empleadoJson(), 201);
      }));

      final e = await servicio.crear(const DatosEmpleado(
        dni: '22222222J',
        nombre: 'Lucía',
        apellidos: 'Pardo Martín',
        rol: RolEmpleado.comercial,
      ));

      expect(enviada.method, 'POST');
      expect(enviada.url.toString(), 'http://api.test/api/empleados');
      expect(jsonDecode(enviada.body)['rol'], 'COMERCIAL');
      expect(e.id, 2);
    });

    test('dar de baja hace DELETE y acepta el 204 vacío', () async {
      late http.Request enviada;
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((req) async {
        enviada = req;
        return respuesta(null, 204);
      }));

      await servicio.darDeBaja(5);

      expect(enviada.method, 'DELETE');
      expect(enviada.url.toString(), 'http://api.test/api/empleados/5');
    });

    test('lee los departamentos', () async {
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((_) async => respuesta([
            {'id': 1, 'nombre': 'Dirección', 'responsableId': 1},
            {'id': 6, 'nombre': 'RRHH', 'responsableId': null},
          ], 200)));

      final lista = await servicio.departamentos();

      expect(lista.map((d) => d.nombre), ['Dirección', 'RRHH']);
      expect(lista.last.responsableId, isNull);
    });

    test('un 409 se convierte en ApiException con el message del backend', () async {
      final servicio = EmpleadoService('http://api.test/api', client: MockClient((_) async => respuesta({
            'timestamp': '2026-12-16T10:00:00',
            'status': 409,
            'error': 'Conflict',
            'message': 'Ya existe un empleado con el DNI 22222222J',
            'path': '/api/empleados',
          }, 409)));

      expect(
        () => servicio.crear(const DatosEmpleado(
          dni: '22222222J',
          nombre: 'Lucía',
          apellidos: 'Pardo',
          rol: RolEmpleado.comercial,
        )),
        throwsA(isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.message, 'message', contains('Ya existe'))),
      );
    });
  });
}
