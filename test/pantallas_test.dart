import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/config/tema.dart';
import 'package:inscrip/modelos/configuracion.dart';
import 'package:inscrip/modelos/inscripcion.dart';
import 'package:inscrip/modelos/transporte.dart';
import 'package:inscrip/pantallas/form_inscripcion.dart';
import 'package:inscrip/pantallas/inicio.dart';
import 'package:inscrip/pantallas/lista_inscripciones.dart';
import 'package:inscrip/pantallas/reinscripcion.dart';
import 'package:inscrip/servicios/inscripciones_repositorio.dart';

/// Nombre largo, para probar que el título se adapta al ancho.
const kNombre = 'UNIDAD EDUCATIVA CRISTIANA PRIVADA JOHN ANDREWS';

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
  Map<String, dynamic>? configura = {
    'nombre_inst': kNombre,
    'gestion_inscrip': 2031,
  };

  @override
  Future<Configuracion> leerConfiguracion() async =>
      Configuracion.fromMap(configura);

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
      transporte: const DatosTransporte(lugar: 'Zona Sur'),
      cuota: 350,
      estado: estado,
    ),
  ];

  @override
  Future<OpcionesTransporte> opcionesTransporte() async =>
      OpcionesTransporte.desdeFilas([
        {'destino': 'Zona Sur', 'nombrec': 'Juan Rojas'},
        {'destino': 'Centro ', 'nombrec': 'Juan Rojas'},
        {'destino': '', 'nombrec': null},
      ]);

  /// Último número registrado por curso.
  final ultimo = {'PKINDER': 4, '1BASICO': 12};
  Inscripcion? grabada;

  @override
  Future<int> siguienteNumero(int gestion, String curso) async =>
      (ultimo[curso] ?? 0) + 1;

  @override
  Future<Inscripcion> crear(Inscripcion i) async =>
      grabada = Inscripcion.fromMap({
        ...i.toMap(),
        'numero': await siguienteNumero(i.gestion, i.curso),
      });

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
      await abrir(
        t,
        Inicio(usuario: 'a@b.c', repositorio: RepoFalso()),
        tamano,
      );
      expect(find.text('Alumno nuevo'), findsOneWidget);
      await abrir(
        t,
        const FormInscripcion(institucion: kNombre, gestion: 2027),
        tamano,
      );
      expect(find.text('Grabar.Reg.'), findsOneWidget);
      await abrir(
        t,
        Reinscripcion(
          institucion: kNombre,
          gestion: 2027,
          repositorio: RepoFalso(),
        ),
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

  testWidgets('Alumno nuevo: título y gestión salen de configura', (t) async {
    await abrir(
      t,
      Inicio(usuario: '', repositorio: RepoFalso()),
      const Size(1280, 720),
    );
    expect(find.text('INSCRIPCIONES GESTIÓN 2031'), findsOneWidget);
    await t.tap(find.text('Alumno nuevo'));
    await t.pumpAndSettle();
    expect(find.text(kNombre), findsOneWidget);
    expect(
      find.text('Inscripciones Alumno Nuevo\nGestión 2031'),
      findsOneWidget,
    );
  });

  testWidgets('El menú avisa si configura no devuelve datos', (t) async {
    await abrir(
      t,
      Inicio(usuario: '', repositorio: RepoFalso()..configura = null),
      const Size(1280, 720),
    );
    expect(find.textContaining('no devolvió datos'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('menú y formulario caben en una ventana angosta', (t) async {
    const angosta = Size(400, 700);
    await abrir(t, Inicio(usuario: 'a@b.c', repositorio: RepoFalso()), angosta);
    expect(find.text('Alumno nuevo'), findsOneWidget);
    await abrir(
      t,
      const FormInscripcion(institucion: kNombre, gestion: 2027),
      angosta,
    );
    expect(find.text(kNombre), findsOneWidget);
  });

  testWidgets('Grabar.Reg. valida los campos obligatorios', (t) async {
    await abrir(
      t,
      const FormInscripcion(institucion: kNombre, gestion: 2027),
      const Size(1280, 720),
    );
    await t.tap(find.text('Grabar.Reg.'));
    await t.pumpAndSettle();
    expect(find.text('Escriba el nombre completo'), findsOneWidget);
    expect(find.text('Obligatorio'), findsNWidgets(2));
  });

  testWidgets('Reinscripción: elegir un alumno abre su formulario', (t) async {
    await abrir(
      t,
      Reinscripcion(
        institucion: kNombre,
        gestion: 2027,
        repositorio: RepoFalso(),
      ),
      const Size(1280, 720),
    );
    await t.enterText(find.byType(TextField), 'perez');
    await t.pumpAndSettle();
    expect(find.text('QUISPE MAMANI ANA'), findsNothing);
    await t.tap(find.text('PEREZ LOPEZ JUAN'));
    await t.pumpAndSettle();
    expect(
      find.text('Reinscripción Alumno Antiguo\nGestión 2027'),
      findsOneWidget,
    );
    expect(find.text('Maria Lopez'), findsOneWidget);
  });

  testWidgets('El número sigue al último del curso y se graba', (t) async {
    final repo = RepoFalso();
    await abrir(
      t,
      FormInscripcion(institucion: kNombre, gestion: 2027, repositorio: repo),
      const Size(1280, 720),
    );
    Future<void> elegir(String curso) async {
      await t.tap(find.byType(DropdownButtonFormField<String>));
      await t.pumpAndSettle();
      await t.tap(find.textContaining('($curso)').last);
      await t.pumpAndSettle();
    }

    await elegir('PKINDER');
    expect(find.text('5'), findsOneWidget);
    await elegir('KINDER');
    expect(find.text('1'), findsOneWidget);

    final campos = find.byType(TextFormField);
    await t.enterText(campos.at(0), 'Perez Lopez Juan');
    await t.enterText(campos.at(5), 'Ana Lopez');
    await t.enterText(campos.at(6), '722');
    // Transporte: la ventana, como en admin.
    await t.tap(find.text('Uso Transporte'));
    await t.pumpAndSettle();
    expect(find.text('EDICIÓN TRANSPORTE ALUMNO'), findsOneWidget);
    expect(find.text('PEREZ LOPEZ JUAN'), findsOneWidget);
    await t.tap(find.text('Graba'));
    await t.pumpAndSettle();
    expect(find.textContaining('Escriba el lugar'), findsOneWidget);
    await t.tap(find.byTooltip('Seleccionar lugar / destino'));
    await t.pumpAndSettle();
    expect(find.text('Centro'), findsOneWidget);
    await t.tap(find.text('Zona Sur'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Seleccionar conductor'));
    await t.pumpAndSettle();
    await t.tap(find.text('Juan Rojas'));
    await t.pumpAndSettle();
    final enVentana = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await t.enterText(enVentana.at(0), 'Calle 1');
    await t.enterText(enVentana.at(2), '150,5');
    await t.tap(find.text('Graba'));
    await t.pumpAndSettle();
    expect(find.textContaining('número entero'), findsOneWidget);
    await t.enterText(enVentana.at(2), '150,00');
    await t.tap(find.text('Graba'));
    await t.pumpAndSettle();
    expect(
      find.text('Transporte: Zona Sur · Juan Rojas · Bs 150'),
      findsOneWidget,
    );
    await t.tap(find.text('Grabar.Reg.'));
    await t.pump();
    expect(repo.grabada?.domicilio, 'Calle 1');
    final m = repo.grabada!.toMap();
    expect(
      [m['usa_transporte'], m['lugar'], m['cuotatrans'], m['conductor']],
      [true, 'Zona Sur', 150, 'Juan Rojas'],
    );
    expect(m['cuotatrans'], isA<int>());
    expect(repo.grabada?.numero, 1);
    expect(repo.grabada?.responsable, 'Ana Lopez (madre)');
    expect(repo.grabada?.telefono, '722');
    await t.pumpAndSettle();
  });

  testWidgets('Transporte: deshacer no cambia nada y se puede quitar', (
    t,
  ) async {
    await abrir(
      t,
      FormInscripcion(
        institucion: kNombre,
        gestion: 2027,
        repositorio: RepoFalso(),
      ),
      const Size(400, 700),
    );
    Future<void> abrirVentana() async {
      await t.tap(find.text('Uso Transporte'));
      await t.pumpAndSettle();
    }

    await abrirVentana();
    await t.tap(find.byTooltip('Deshacer / Cancelar edición'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await abrirVentana();
    final campos = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await t.enterText(campos.at(1), 'Centro');
    await t.tap(find.text('Graba'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await abrirVentana();
    await t.tap(find.text('Quitar transporte'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('Lista: se puede cambiar el estado', (t) async {
    final repo = RepoFalso();
    await abrir(
      t,
      ListaInscripciones(gestion: 2027, repositorio: repo),
      const Size(1280, 720),
    );
    expect(find.byIcon(Icons.directions_bus), findsOneWidget);
    await t.tap(find.text('Pendiente'));
    await t.pumpAndSettle();
    await t.tap(find.text('Anulado'));
    await t.pumpAndSettle();
    expect(repo.estado, 'Anulado');
    expect(find.textContaining('0 inscripciones activas'), findsOneWidget);
  });
}
