import '../config/app_config.dart';

/// Datos de la tabla `configura` de Supabase (una sola fila).
class Configuracion {
  /// Nombre de la institución (`nombre_inst`).
  final String institucion;

  /// Gestión para la que se inscribe (`gestion_inscrip`).
  final int gestion;

  /// Si no es null, explica por qué se usan valores por defecto.
  final String? aviso;

  const Configuracion({
    required this.institucion,
    required this.gestion,
    this.aviso,
  });

  /// Valores por defecto, cuando no se pudo leer `configura`.
  factory Configuracion.porDefecto(String aviso) => Configuracion(
    institucion: AppConfig.nombreColegio,
    gestion: AppConfig.gestion,
    aviso: aviso,
  );

  /// [fila] es null si la tabla está vacía o el usuario no tiene permiso.
  factory Configuracion.fromMap(Map<String, dynamic>? fila) {
    if (fila == null) {
      return Configuracion.porDefecto(
        'La tabla "configura" no devolvió datos (vacía o sin permiso de '
        'lectura).',
      );
    }
    final nombre = fila['nombre_inst']?.toString().trim() ?? '';
    final gestion = num.tryParse(
      fila['gestion_inscrip']?.toString().trim() ?? '',
    )?.toInt();
    final gestionValida = gestion != null && gestion >= 2020 && gestion <= 2100;
    final faltan = [
      if (nombre.isEmpty) 'nombre_inst',
      if (!gestionValida) 'gestion_inscrip',
    ];
    return Configuracion(
      institucion: nombre.isEmpty ? AppConfig.nombreColegio : nombre,
      gestion: gestionValida ? gestion : AppConfig.gestion,
      aviso: faltan.isEmpty
          ? null
          : 'En la tabla "configura" falta o no es válido: '
                '${faltan.join(', ')}.',
    );
  }
}
