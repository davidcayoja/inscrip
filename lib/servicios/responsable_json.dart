import 'dart:convert';

/// Formato del campo `telefono` en las tablas de curso de `control`:
/// `[{"responsable": "..."}, {"telefono": "..."}]`.
/// Se usa el mismo formato en `inscripciones` para poder pasar los datos
/// a las tablas de curso sin conversiones.
const String kClaveResponsable = 'responsable';

typedef ResponsableJson = ({String responsable, String telefono});

/// Arma el JSON de `telefono` con el responsable y su teléfono.
List<Map<String, String>> armarResponsableJson(
  String responsable,
  String telefono,
) => [
  {kClaveResponsable: responsable.trim()},
  {'telefono': telefono.trim()},
];

/// Lee el JSON de `telefono` tal como lo guarda `control`. Acepta lista de
/// mapas, un mapa, un texto JSON o un teléfono suelto; también la clave mal
/// escrita "reponsable" y el formato antiguo `{"Madre": "7xxxx"}`.
ResponsableJson leerResponsableJson(dynamic valor) {
  final responsables = <String>[];
  final telefonos = <String>[];

  void leerMapa(Map m) {
    var reconocida = false;
    for (final e in m.entries) {
      final k = e.key.toString().trim().toLowerCase();
      final v = e.value?.toString().trim() ?? '';
      if (k == 'reponsable' || k == 'responsable' || k == 'nombre') {
        reconocida = true;
        if (v.isNotEmpty) responsables.add(v);
      } else if (k == 'telefono' || k == 'teléfono' || k == 'celular') {
        reconocida = true;
        if (v.isNotEmpty) telefonos.add(v);
      }
    }
    if (!reconocida) {
      for (final e in m.entries) {
        responsables.add(e.key.toString().trim());
        final v = e.value?.toString().trim() ?? '';
        if (v.isNotEmpty) telefonos.add(v);
      }
    }
  }

  dynamic v = valor;
  if (v is String) {
    final t = v.trim();
    if (t.isNotEmpty) {
      try {
        v = jsonDecode(t);
      } catch (_) {
        v = t;
      }
      if (v is! Map && v is! List) v = [t];
    }
  }
  if (v is Map) {
    leerMapa(v);
  } else if (v is List) {
    for (final e in v) {
      if (e is Map) {
        leerMapa(e);
      } else if (e != null && e.toString().trim().isNotEmpty) {
        telefonos.add(e.toString().trim());
      }
    }
  }

  return (
    responsable: responsables.join(' / '),
    telefono: telefonos.join(' / '),
  );
}
