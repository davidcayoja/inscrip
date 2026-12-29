/// Nombres de tablas de Supabase usadas por la app.
///
/// El proyecto Supabase es el MISMO de `control` (mismas credenciales en
/// `.env`). Las tablas de `control` se leen; la única tabla propia de esta
/// app es [inscripciones].
class Tablas {
  Tablas._();

  /// Tabla propia de esta app (crear con
  /// `supabase/migrations/001_inscripciones.sql`).
  static const String inscripciones = 'inscripciones';

  /// Libro contable central de `control`. Esta app NO escribe en él todavía:
  /// el cobro de matrícula/inscripción se decide en docs/CONSIDERACIONES.md.
  static const String ingresosEgresos = 'ingresos_egresos';

  /// Datos generales de la institución (solo lectura).
  static const String configura = 'configura';

  /// Destinos (`destino`) y conductores (`nombrec`) del transporte escolar;
  /// los mantiene `admin` (solo lectura).
  static const String conductores = 'conductores';

  // Las tablas de alumnos son una por curso y se llaman como el curso
  // (PKINDER, 1BASICO, …): ver servicios/cursos.dart.
}
