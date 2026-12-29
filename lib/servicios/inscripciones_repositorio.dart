import 'package:supabase_flutter/supabase_flutter.dart';

import '../modelos/configuracion.dart';
import '../modelos/inscripcion.dart';
import '../modelos/transporte.dart';
import 'cursos.dart';
import 'responsable_json.dart';
import 'tablas.dart';

/// Alumno de la gestión actual, leído de una tabla de curso de `control`.
class AlumnoControl {
  final String curso; // nombre de tabla (1BASICO)
  final int numero; // número de lista: identifica al alumno en su curso
  final String nombre;
  final num cuota;
  final String responsable;
  final String telefono;
  final String domicilio;
  final String estado;

  const AlumnoControl({
    required this.curso,
    required this.numero,
    required this.nombre,
    required this.cuota,
    required this.responsable,
    required this.telefono,
    required this.domicilio,
    required this.estado,
  });

  factory AlumnoControl.fromMap(String curso, Map<String, dynamic> m) {
    final resp = leerResponsableJson(m['telefono']);
    return AlumnoControl(
      curso: curso,
      numero: (m['numero'] as num).toInt(),
      nombre: m['nombre']?.toString() ?? '',
      cuota: (m['cuota'] as num?) ?? 0,
      responsable: resp.responsable,
      telefono: resp.telefono,
      domicilio: m['domicilio']?.toString() ?? '',
      estado: m['estado']?.toString() ?? '',
    );
  }

  /// Curso al que se reinscribe si aprueba. Null si egresa.
  String? get cursoSiguiente => siguienteCurso(curso);
}

/// Acceso a datos. Las pantallas no llaman a Supabase directamente, para
/// que la lógica se pueda probar y cambiar en un solo lugar.
class InscripcionesRepositorio {
  InscripcionesRepositorio([SupabaseClient? cliente])
    : _db = cliente ?? Supabase.instance.client;

  final SupabaseClient _db;

  // ── Configuración (solo lectura) ─────────────────────────────────

  /// Nombre de la institución y gestión de inscripción.
  Future<Configuracion> leerConfiguracion() async {
    final fila = await _db
        .from(Tablas.configura)
        .select('nombre_inst, gestion_inscrip')
        .limit(1)
        .maybeSingle()
        .timeout(const Duration(seconds: 15));
    return Configuracion.fromMap(fila);
  }

  /// Destinos y conductores del transporte escolar.
  Future<OpcionesTransporte> opcionesTransporte() async =>
      OpcionesTransporte.desdeFilas(
        await _db.from(Tablas.conductores).select('destino, nombrec'),
      );

  // ── Inscripciones ────────────────────────────────────────────────

  Future<List<Inscripcion>> listar(int gestion, {String? curso}) async {
    var q = _db.from(Tablas.inscripciones).select().eq('gestion', gestion);
    if (curso != null) q = q.eq('curso', curso);
    final filas = await q.order('curso').order('nombre');
    final lista = filas.map(Inscripcion.fromMap).toList();
    lista.sort((a, b) {
      final c = ordenCurso(a.curso).compareTo(ordenCurso(b.curso));
      return c != 0 ? c : a.nombre.compareTo(b.nombre);
    });
    return lista;
  }

  /// Número que le toca al próximo alumno de [curso]: el mayor registrado en
  /// la gestión más uno, o 1 si no hay ninguno (o la tabla aún no se creó).
  /// Cuenta también los anulados, para no repetir números.
  Future<int> siguienteNumero(int gestion, String curso) async {
    final List<Map<String, dynamic>> filas;
    try {
      filas = await _db
          .from(Tablas.inscripciones)
          .select('numero')
          .eq('gestion', gestion)
          .eq('curso', curso)
          .order('numero', ascending: false)
          .limit(1);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST205') return 1; // la tabla no existe
      rethrow;
    }
    if (filas.isEmpty) return 1;
    return ((filas.first['numero'] as num?)?.toInt() ?? 0) + 1;
  }

  /// Inserta con el siguiente número del curso y devuelve la fila creada. Lanza [InscripcionException] si los
  /// datos no son válidos o el alumno ya está inscrito en esa gestión.
  Future<Inscripcion> crear(Inscripcion i) async {
    final errores = i.validar();
    if (errores.isNotEmpty) throw InscripcionException(errores.join('\n'));
    if (await yaInscrito(i)) {
      throw InscripcionException(
        '${normalizarNombre(i.nombre)} ya tiene una inscripción en la '
        'gestión ${i.gestion}.',
      );
    }
    // Si otra computadora tomó el mismo número a la vez, se pide otro.
    for (var intento = 1; ; intento++) {
      final numero = await siguienteNumero(i.gestion, i.curso);
      try {
        final fila = await _db
            .from(Tablas.inscripciones)
            .insert({...i.toMap(), 'numero': numero})
            .select()
            .single();
        return Inscripcion.fromMap(fila);
      } on PostgrestException catch (e) {
        if (e.code == 'PGRST204') {
          throw InscripcionException(
            'A la tabla "inscripciones" le falta una columna. Ejecute los '
            'scripts de supabase/migrations/ en Supabase. (${e.message})',
          );
        }
        final repetido =
            e.code == '23505' &&
            e.message.contains('inscripciones_numero_unico');
        if (!repetido || intento == 3) rethrow;
      }
    }
  }

  Future<void> cambiarEstado(int id, String estado) async {
    if (!kEstadosInscripcion.contains(estado)) {
      throw InscripcionException('Estado no válido: $estado');
    }
    final filas = await _db
        .from(Tablas.inscripciones)
        .update({'estado': estado})
        .eq('id', id)
        .select('id');
    if (filas.isEmpty) {
      throw const InscripcionException(
        'No se actualizó (sin permiso o inscripción inexistente).',
      );
    }
  }

  /// Un alumno antiguo se identifica por curso+número anterior; uno nuevo,
  /// por CI (si lo tiene) o por nombre.
  Future<bool> yaInscrito(Inscripcion i) async {
    var q = _db
        .from(Tablas.inscripciones)
        .select('id')
        .eq('gestion', i.gestion)
        .neq('estado', 'Anulado');
    if (i.tipo == TipoInscripcion.antiguo) {
      q = q
          .eq('curso_anterior', i.cursoAnterior!)
          .eq('numero_anterior', i.numeroAnterior!);
    } else if (i.ci.trim().isNotEmpty) {
      q = q.eq('ci', i.ci.trim());
    } else {
      q = q.eq('nombre', normalizarNombre(i.nombre));
    }
    final filas = await q.limit(1);
    return filas.isNotEmpty;
  }

  // ── Tablas de curso de control (solo lectura) ────────────────────

  /// Alumnos de un curso de la gestión actual. Tolera tablas sin las
  /// columnas opcionales (`estado`, `domicilio`), igual que `control`.
  Future<List<AlumnoControl>> alumnosDeCurso(String curso) async {
    final tabla = tablaCurso(curso);
    if (tabla == null) throw InscripcionException('Curso desconocido: $curso');
    List<Map<String, dynamic>> filas;
    try {
      filas = await _db
          .from(tabla)
          .select('numero, nombre, cuota, telefono, estado, domicilio')
          .order('numero');
    } on PostgrestException {
      filas = await _db
          .from(tabla)
          .select('numero, nombre, cuota, telefono')
          .order('numero');
    }
    return filas
        .where((f) => f['numero'] != null)
        .map((f) => AlumnoControl.fromMap(tabla, f))
        .toList();
  }
}

class InscripcionException implements Exception {
  final String mensaje;
  const InscripcionException(this.mensaje);

  @override
  String toString() => mensaje;
}
