import '../servicios/cursos.dart' as cursos;
import '../servicios/responsable_json.dart';
import 'transporte.dart';

/// Tipo de inscripción.
enum TipoInscripcion {
  /// Alumno que estuvo en el colegio la gestión anterior (está en una tabla
  /// de curso de `control`).
  antiguo('ANTIGUO'),

  /// Alumno nuevo en el colegio.
  nuevo('NUEVO');

  const TipoInscripcion(this.valor);
  final String valor;

  static TipoInscripcion desde(String? v) =>
      v?.toUpperCase() == 'ANTIGUO' ? antiguo : nuevo;
}

/// Estado de la inscripción.
const List<String> kEstadosInscripcion = ['Pendiente', 'Inscrito', 'Anulado'];

/// Una fila de la tabla `inscripciones` (ver
/// `supabase/migrations/001_inscripciones.sql`).
class Inscripcion {
  final int? id;
  final int gestion;

  /// Número correlativo en su curso y gestión. Lo asigna el repositorio al
  /// grabar; null si todavía no se grabó.
  final int? numero;
  final TipoInscripcion tipo;

  /// Nombre de tabla del curso al que se inscribe (`2BASICO`).
  final String curso;
  final String nombre;
  final String ci;
  final DateTime? fechaNacimiento;

  /// Teléfono del propio alumno; el de los responsables es [telefono].
  final String telefonoAlumno;
  final String responsable;
  final String telefono;
  final String domicilio;

  /// Datos del transporte escolar; null si no lo usará.
  final DatosTransporte? transporte;
  bool get usaTransporte => transporte != null;
  final num cuota;
  final String estado;
  final String observaciones;

  /// Si es [TipoInscripcion.antiguo]: tabla y número de lista que tenía en
  /// la gestión anterior (identificación del alumno en `control`).
  final String? cursoAnterior;
  final int? numeroAnterior;

  final DateTime? creadoEn;

  const Inscripcion({
    this.id,
    required this.gestion,
    this.numero,
    required this.tipo,
    required this.curso,
    required this.nombre,
    this.ci = '',
    this.fechaNacimiento,
    this.telefonoAlumno = '',
    this.responsable = '',
    this.telefono = '',
    this.domicilio = '',
    this.transporte,
    this.cuota = 0,
    this.estado = 'Pendiente',
    this.observaciones = '',
    this.cursoAnterior,
    this.numeroAnterior,
    this.creadoEn,
  });

  /// Código corto del curso (`2P`), el que usa `ingresos_egresos.curso`.
  String get codigoCurso => cursos.codigoCurso(curso);

  /// Valida los datos mínimos. Devuelve la lista de errores (vacía si todo
  /// está bien).
  List<String> validar() {
    final errores = <String>[];
    if (nombre.trim().length < 5) {
      errores.add('El nombre completo del alumno es obligatorio.');
    }
    if (cursos.tablaCurso(curso) == null) errores.add('Elija un curso válido.');
    if (responsable.trim().isEmpty) {
      errores.add('El nombre del responsable es obligatorio.');
    }
    if (telefono.trim().isEmpty) errores.add('El teléfono es obligatorio.');
    if (cuota < 0) errores.add('La cuota no puede ser negativa.');
    if (!kEstadosInscripcion.contains(estado)) {
      errores.add('Estado no válido.');
    }
    if (tipo == TipoInscripcion.antiguo &&
        (cursoAnterior == null || numeroAnterior == null)) {
      errores.add('Falta el curso y número del alumno en la gestión anterior.');
    }
    return errores;
  }

  /// Mapa para insertar/actualizar en Supabase (sin `id`, `numero` ni
  /// `creado_en`).
  Map<String, dynamic> toMap() => {
    'gestion': gestion,
    'tipo': tipo.valor,
    'curso': curso,
    'codigo_curso': codigoCurso,
    'nombre': normalizarNombre(nombre),
    'ci': ci.trim(),
    'fecha_nacimiento': fechaNacimiento?.toIso8601String().substring(0, 10),
    'telefono_alumno': telefonoAlumno.trim(),
    'telefono': armarResponsableJson(responsable, telefono),
    'domicilio': domicilio.trim(),
    'usa_transporte': usaTransporte,
    // Columnas de 002_transporte.sql: solo se envían si hacen falta.
    if (transporte case final t?) ...{
      'lugar': t.lugar,
      'cuotatrans': t.cuota,
      'conductor': t.conductor,
    },
    'cuota': cuota == cuota.roundToDouble() ? cuota.round() : cuota,
    'estado': estado,
    'observaciones': observaciones.trim(),
    'curso_anterior': cursoAnterior,
    'numero_anterior': numeroAnterior,
  };

  factory Inscripcion.fromMap(Map<String, dynamic> m) {
    final resp = leerResponsableJson(m['telefono']);
    return Inscripcion(
      id: (m['id'] as num?)?.toInt(),
      gestion: (m['gestion'] as num).toInt(),
      numero: (m['numero'] as num?)?.toInt(),
      tipo: TipoInscripcion.desde(m['tipo']?.toString()),
      curso: m['curso']?.toString() ?? '',
      nombre: m['nombre']?.toString() ?? '',
      ci: m['ci']?.toString() ?? '',
      fechaNacimiento: DateTime.tryParse(
        m['fecha_nacimiento']?.toString() ?? '',
      ),
      telefonoAlumno: m['telefono_alumno']?.toString() ?? '',
      responsable: resp.responsable,
      telefono: resp.telefono,
      domicilio: m['domicilio']?.toString() ?? '',
      transporte: m['usa_transporte'] == true
          ? DatosTransporte(
              lugar: m['lugar']?.toString() ?? '',
              cuota: (m['cuotatrans'] as num?) ?? 0,
              conductor: m['conductor']?.toString() ?? '',
            )
          : null,
      cuota: (m['cuota'] as num?) ?? 0,
      estado: m['estado']?.toString() ?? 'Pendiente',
      observaciones: m['observaciones']?.toString() ?? '',
      cursoAnterior: m['curso_anterior']?.toString(),
      numeroAnterior: (m['numero_anterior'] as num?)?.toInt(),
      creadoEn: DateTime.tryParse(m['creado_en']?.toString() ?? ''),
    );
  }
}

/// Nombre en mayúsculas y con un solo espacio entre palabras, como se
/// guardan los nombres en las tablas de curso.
String normalizarNombre(String nombre) =>
    nombre.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
