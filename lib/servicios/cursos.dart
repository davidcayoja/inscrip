/// Cursos del colegio, con los MISMOS identificadores que la app `control`.
///
/// En Supabase cada curso tiene su tabla de alumnos con el nombre largo
/// (`PKINDER`, `1BASICO`, …) y en el libro contable (`ingresos_egresos.curso`)
/// se guarda el código corto (`PK`, `1P`, …). Mantener este archivo
/// sincronizado con `control/lib/servicios/cursos.dart`.
const Map<String, String> kCodigosCurso = {
  'PKINDER': 'PK',
  'KINDER': 'KI',
  '1BASICO': '1P',
  '2BASICO': '2P',
  '3BASICO': '3P',
  '4BASICO': '4P',
  '5BASICO': '5P',
  '6BASICO': '6P',
  '1SECUN': '1S',
  '2SECUN': '2S',
  '3SECUN': '3S',
  '4SECUN': '4S',
  '5SECUN': '5S',
  '6SECUN': '6S',
};

/// Nombres de tabla de los cursos, en orden (PKINDER … 6SECUN).
final List<String> kCursos = List.unmodifiable(kCodigosCurso.keys);

/// Nombre legible para mostrar en pantalla (`1BASICO` → `1ro Primaria`).
const Map<String, String> kNombresCurso = {
  'PKINDER': 'Pre Kinder',
  'KINDER': 'Kinder',
  '1BASICO': '1ro Primaria',
  '2BASICO': '2do Primaria',
  '3BASICO': '3ro Primaria',
  '4BASICO': '4to Primaria',
  '5BASICO': '5to Primaria',
  '6BASICO': '6to Primaria',
  '1SECUN': '1ro Secundaria',
  '2SECUN': '2do Secundaria',
  '3SECUN': '3ro Secundaria',
  '4SECUN': '4to Secundaria',
  '5SECUN': '5to Secundaria',
  '6SECUN': '6to Secundaria',
};

/// Convierte un nombre de curso (`1BASICO`) o un código (`1p`) en su código
/// corto en mayúsculas (`1P`). Si no lo reconoce, devuelve el texto en
/// mayúsculas y sin espacios en los extremos.
String codigoCurso(String curso) {
  final c = curso.toUpperCase().trim();
  return kCodigosCurso[c] ?? c;
}

/// Nombre de la tabla de alumnos de un curso a partir de su código (`1P` →
/// `1BASICO`) o de su nombre (`1basico` → `1BASICO`). Devuelve null si el
/// curso no se reconoce.
String? tablaCurso(String curso) {
  final codigo = codigoCurso(curso);
  for (final e in kCodigosCurso.entries) {
    if (e.value == codigo) return e.key;
  }
  return null;
}

/// Posición del curso para ordenar listados (PK = 1 … 6S = 14).
/// Los cursos desconocidos van al final (99).
int ordenCurso(String curso) {
  final indice = kCodigosCurso.values.toList().indexOf(codigoCurso(curso));
  return indice == -1 ? 99 : indice + 1;
}

/// Curso al que pasa un alumno que aprueba [curso] (`1BASICO` → `2BASICO`).
/// Devuelve null si egresa (6SECUN) o si el curso no se reconoce.
String? siguienteCurso(String curso) {
  final tabla = tablaCurso(curso);
  if (tabla == null) return null;
  final i = kCursos.indexOf(tabla);
  return i + 1 < kCursos.length ? kCursos[i + 1] : null;
}
