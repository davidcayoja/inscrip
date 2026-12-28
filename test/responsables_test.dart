import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/servicios/responsables.dart';

void main() {
  void ida(Responsables r, String nombres, String telefonos) {
    expect(r.nombres, nombres);
    expect(r.telefonos, telefonos);
    final v = Responsables.desdeTextos(nombres, telefonos);
    expect(
      [v.padre, v.telefonoPadre, v.madre, v.telefonoMadre, v.identificados],
      [r.padre, r.telefonoPadre, r.madre, r.telefonoMadre, true],
    );
  }

  test('padre y madre: se guardan y se vuelven a leer igual', () {
    ida(
      const Responsables(
        padre: 'Luis Soto',
        telefonoPadre: '711',
        madre: 'Ana Pérez',
        telefonoMadre: '722',
      ),
      'Luis Soto (padre) / Ana Pérez (madre)',
      '711 / 722',
    );
  });

  test('solo la madre, o el padre sin teléfono: no se confunden', () {
    ida(
      const Responsables(madre: 'Ana Pérez', telefonoMadre: '722'),
      'Ana Pérez (madre)',
      '722',
    );
    ida(
      const Responsables(
        padre: 'Luis Soto',
        madre: 'Ana Pérez',
        telefonoMadre: '722',
      ),
      'Luis Soto (padre) / Ana Pérez (madre)',
      '- / 722',
    );
  });

  test('respeta otra aclaración, como (tutor)', () {
    const r = Responsables(padre: 'Juan Soto (tutor)', telefonoPadre: '1');
    expect(r.nombres, 'Juan Soto (tutor)');
  });

  test('datos antiguos sin rótulo: por orden y sin identificar', () {
    final r = Responsables.desdeTextos('Maria Lopez', '711 722');
    expect(r.padre, 'Maria Lopez');
    expect(r.telefonoPadre, '711 722');
    expect(r.identificados, isFalse);
    final m = Responsables.desdeTextos('Luis / Ana (madre)', '711 / 722');
    expect([m.padre, m.madre], ['Luis', 'Ana']);
    expect([m.telefonoPadre, m.telefonoMadre], ['711', '722']);
    final solo = Responsables.desdeTextos('', '711');
    expect([solo.telefonoPadre, solo.identificados], ['711', false]);
    expect(Responsables.desdeTextos('', '').identificados, isTrue);
  });
}
