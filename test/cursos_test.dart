import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/config/app_config.dart';
import 'package:inscrip/servicios/cursos.dart';

void main() {
  test('códigos y tablas iguales a control', () {
    expect(codigoCurso('1BASICO'), '1P');
    expect(codigoCurso('pkinder'), 'PK');
    expect(tablaCurso('6s'), '6SECUN');
    expect(tablaCurso('XX'), isNull);
    expect(kCursos.length, 14);
    expect(kNombresCurso.keys, kCursos);
  });

  test('siguienteCurso', () {
    expect(siguienteCurso('PKINDER'), 'KINDER');
    expect(siguienteCurso('KINDER'), '1BASICO');
    expect(siguienteCurso('6BASICO'), '1SECUN');
    expect(siguienteCurso('5S'), '6SECUN');
    expect(siguienteCurso('6SECUN'), isNull);
    expect(siguienteCurso('raro'), isNull);
  });

  test('ordenCurso', () {
    expect(ordenCurso('PK'), 1);
    expect(ordenCurso('6SECUN'), 14);
    expect(ordenCurso('??'), 99);
  });

  test('gestionPorFecha', () {
    expect(gestionPorFecha(DateTime(2026, 12, 26)), 2027);
    expect(gestionPorFecha(DateTime(2027, 2, 1)), 2027);
    expect(gestionPorFecha(DateTime(2026, 7, 1)), 2027);
    expect(gestionPorFecha(DateTime(2026, 6, 30)), 2026);
  });
}
