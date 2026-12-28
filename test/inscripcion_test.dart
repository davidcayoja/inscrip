import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/modelos/inscripcion.dart';
import 'package:inscrip/servicios/responsable_json.dart';

void main() {
  const base = Inscripcion(
    gestion: 2027,
    tipo: TipoInscripcion.nuevo,
    curso: '2BASICO',
    nombre: '  perez   lopez juan ',
    responsable: 'Maria Lopez',
    telefono: '71234567',
    telefonoAlumno: ' 60000001 ',
    cuota: 350.0,
  );

  test('toMap usa los formatos de control', () {
    final m = base.toMap();
    expect(m['nombre'], 'PEREZ LOPEZ JUAN');
    expect(m['codigo_curso'], '2P');
    expect(m['cuota'], 350);
    expect(m['cuota'], isA<int>());
    expect(m['telefono'], [
      {'responsable': 'Maria Lopez'},
      {'telefono': '71234567'},
    ]);
  });

  test('fromMap(toMap) conserva los datos', () {
    final i = Inscripcion.fromMap({...base.toMap(), 'id': 1});
    expect(i.id, 1);
    expect(i.responsable, 'Maria Lopez');
    expect(i.telefono, '71234567');
    expect(i.telefonoAlumno, '60000001');
    expect(i.codigoCurso, '2P');
  });

  test('varios responsables se guardan en las dos partes del JSON', () {
    const nombres = 'Ana Pérez (madre) / Luis Soto (padre)';
    const telefonos = '71234567 / 76543210';
    final json = armarResponsableJson(nombres, telefonos);
    expect(json, [
      {'responsable': nombres},
      {'telefono': telefonos},
    ]);
    expect(leerResponsableJson(json), (
      responsable: nombres,
      telefono: telefonos,
    ));
  });

  test('validar', () {
    expect(base.validar(), isEmpty);
    const mal = Inscripcion(
      gestion: 2027,
      tipo: TipoInscripcion.antiguo,
      curso: 'NOEXISTE',
      nombre: 'ab',
    );
    expect(mal.validar().length, 5);
  });

  test('leerResponsableJson acepta formatos antiguos', () {
    expect(leerResponsableJson('{"Madre": "7111"}'), (
      responsable: 'Madre',
      telefono: '7111',
    ));
    expect(leerResponsableJson('7222').telefono, '7222');
    expect(
      leerResponsableJson([
        {'reponsable': 'Ana'},
        {'telefono': '7333'},
      ]),
      (responsable: 'Ana', telefono: '7333'),
    );
  });
}
