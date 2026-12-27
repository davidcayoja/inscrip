import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/config/tema.dart';
import 'package:inscrip/modelos/inscripcion.dart';
import 'package:inscrip/pantallas/form_inscripcion.dart';
import 'package:inscrip/pantallas/inicio.dart';
import 'package:inscrip/pantallas/lista_inscripciones.dart';
import 'package:inscrip/pantallas/reinscripcion.dart';
import 'package:inscrip/servicios/inscripciones_repositorio.dart';

AlumnoControl alumno(String curso, int numero, String nombre) => AlumnoControl(
  curso: curso,
  numero: numero,
  nombre: nombre,
  cuota: 350,
  responsable: 'Maria Lopez',
  telefono: '71234567',
  domicilio: 'Av. Siempre Viva 123',
  estado: numero == 2 ? 'Retirado' : '',
);

/// Repositorio con datos ficticios, sin Supabase.
class RepoFalso implements InscripcionesRepositorio {
  String estado = 'Pendiente';

  @override
  Future<List<AlumnoControl>> alumnosDeCurso(String curso) async => [
    alumno(curso, 1, 'PEREZ LOPEZ JUAN'),
    alumno(curso, 2, 'QUISPE MAMANI ANA'),
  ];

  @override
  Future<List<Inscripcion>> listar(int gestion, {String? curso}) async => [
    Inscripcion(
      id: 1,
      gestion: gestion,
      tipo: TipoInscripcion.nuevo,
      curso: '2BASICO',
      nombre: 'PEREZ LOPEZ JUAN',
      responsable: 'Maria Lopez',
      telefono: '71234567',
      cuota: 350,
      estado: estado,
    ),
  ];

  @override
  Future<void> cambiarEstado(int id, String nuevo) async => estado = nuevo;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<void> abrir(WidgetTester t, Widget pantalla, Size tamano) async {
  t.view.physicalSize = tamano;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: temaApp(), home: pantalla));
  await t.pumpAndSettle();
}

void main() {
  // Un desborde de diseño hace fallar la prueba.
  for (final tamano in const [Size(1280, 720), Size(700, 500)]) {
    testWidgets('las pantallas caben en $tamano', (t) async {
      await abrir(t, const Inicio(usuario: 'a@b.c'), tamano);
      expect(find.text('Alumno nuevo'), findsOneWidget);
      await abrir(t, const FormInscripcion(gestion: 2027), tamano);
      expect(find.text('Grabar.Reg.'), findsOneWidget);
      await abrir(
        t,
        Reinscripcion(gestion: 2027, repositorio: RepoFalso()),
        tamano,
      );
      expect(find.text('RETIRADO'), findsOneWidget);
      await abrir(
        t,
        ListaInscripciones(gestion: 2027, repositorio: RepoFalso()),
        tamano,
      );
      expect(find.textContaining('1 inscripciones activas'), findsOneWidget);
    });
  }

  testWidgets('Grabar.Reg. valida los campos obligatorios', (t) async {
    await abrir(t, const FormInscripcion(gestion: 2027), const Size(1280, 720));
    await t.tap(find.text('Grabar.Reg.'));
    await t.pumpAndSettle();
    expect(find.text('Escriba el nombre completo'), findsOneWidget);
    expect(find.text('Obligatorio'), findsNWidgets(2));
  });

  testWidgets('Reinscripción: elegir un alumno abre su formulario', (t) async {
    await abrir(
      t,
      Reinscripcion(gestion: 2027, repositorio: RepoFalso()),
      const Size(1280, 720),
    );
    await t.enterText(find.byType(TextField), 'perez');
    await t.pumpAndSettle();
    expect(find.text('QUISPE MAMANI ANA'), findsNothing);
    await t.tap(find.text('PEREZ LOPEZ JUAN'));
    await t.pumpAndSettle();
    expect(find.text('Reinscripción · gestión 2027'), findsOneWidget);
    expect(find.text('Maria Lopez'), findsOneWidget);
  });

  testWidgets('Lista: se puede cambiar el estado', (t) async {
    final repo = RepoFalso();
    await abrir(
      t,
      ListaInscripciones(gestion: 2027, repositorio: repo),
      const Size(1280, 720),
    );
    await t.tap(find.text('Pendiente'));
    await t.pumpAndSettle();
    await t.tap(find.text('Anulado'));
    await t.pumpAndSettle();
    expect(repo.estado, 'Anulado');
    expect(find.textContaining('0 inscripciones activas'), findsOneWidget);
  });
}
