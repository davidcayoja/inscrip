import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Datos generales de la aplicación de inscripciones.
class AppConfig {
  AppConfig._();

  static const String nombreColegio = 'JOHN ANDREWS';
  static const String tituloApp = 'Inscripciones';

  /// Gestión (año escolar) para la que se reciben inscripciones.
  ///
  /// Se toma de `GESTION_INSCRIPCION` en `.env` si existe; si no, se calcula
  /// con [gestionPorFecha].
  static int get gestion {
    final env = dotenv.isInitialized ? dotenv.env['GESTION_INSCRIPCION'] : null;
    return int.tryParse(env?.trim() ?? '') ?? gestionPorFecha(DateTime.now());
  }
}

/// Gestión que corresponde inscribir en [fecha]: desde julio se inscribe
/// para el año siguiente; de enero a junio, para el año en curso.
int gestionPorFecha(DateTime fecha) =>
    fecha.month >= 7 ? fecha.year + 1 : fecha.year;
