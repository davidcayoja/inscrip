/// Datos del transporte escolar de un alumno.
class DatosTransporte {
  /// Lugar o destino donde se recoge o deja al alumno.
  final String lugar;
  final num cuota;
  final String conductor;

  const DatosTransporte({this.lugar = '', this.cuota = 0, this.conductor = ''});

  /// Resumen en una línea: `Zona Sur · Juan Pérez · Bs 150`.
  String get resumen => [
    if (lugar.isNotEmpty) lugar,
    if (conductor.isNotEmpty) conductor,
    if (cuota > 0) 'Bs $cuota',
  ].join(' · ');
}

/// Listas para elegir, leídas de la tabla `conductores`.
class OpcionesTransporte {
  final List<String> destinos;
  final List<String> conductores;

  const OpcionesTransporte({
    this.destinos = const [],
    this.conductores = const [],
  });

  /// Sin vacíos ni repetidos, en orden alfabético.
  factory OpcionesTransporte.desdeFilas(List<Map<String, dynamic>> filas) {
    List<String> unicos(String campo) => {
      for (final f in filas)
        if ((f[campo]?.toString().trim() ?? '').isNotEmpty)
          f[campo].toString().trim(),
    }.toList()..sort();
    return OpcionesTransporte(
      destinos: unicos('destino'),
      conductores: unicos('nombrec'),
    );
  }
}
