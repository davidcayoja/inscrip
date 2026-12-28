/// Padre y madre del alumno, con sus teléfonos.
///
/// En la base se guardan en las dos partes del JSON `telefono` (ver
/// `responsable_json.dart`), en el mismo orden y separados con " / ":
/// `LUIS SOTO (padre) / ANA PEREZ (madre)` y `71234567 / 76543210`.
/// Si a uno le falta el teléfono se escribe "-", para no perder el orden.
class Responsables {
  final String padre;
  final String telefonoPadre;
  final String madre;
  final String telefonoMadre;

  /// false si los textos leídos no dicen quién es el padre y quién la madre
  /// (datos antiguos de `control`): se reparten por orden y hay que revisar.
  final bool identificados;

  const Responsables({
    this.padre = '',
    this.telefonoPadre = '',
    this.madre = '',
    this.telefonoMadre = '',
    this.identificados = true,
  });

  static final _separador = RegExp(r'\s+/\s+|\n');
  static final _esPadre = RegExp(
    r'\s*\((padre|pap[aá])\)',
    caseSensitive: false,
  );
  static final _esMadre = RegExp(
    r'\s*\((madre|mam[aá])\)',
    caseSensitive: false,
  );

  static List<String> _partes(String texto) => texto
      .split(_separador)
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  /// Separa los textos de nombres y teléfonos.
  factory Responsables.desdeTextos(String nombres, String telefonos) {
    final n = _partes(nombres);
    final t = _partes(telefonos);
    final nombre = ['', '']; // 0 = padre, 1 = madre
    final telefono = ['', ''];
    final lugar = <int>[]; // lugar que ocupa cada nombre
    var identificados = true;

    void agregar(List<String> destino, int i, String texto) =>
        destino[i] = destino[i].isEmpty ? texto : '${destino[i]}, $texto';

    // Primero los que dicen (padre) o (madre); los demás, por orden.
    for (final p in n) {
      lugar.add(
        _esPadre.hasMatch(p)
            ? 0
            : _esMadre.hasMatch(p)
            ? 1
            : -1,
      );
    }
    for (var i = 0; i < n.length; i++) {
      if (lugar[i] < 0) {
        identificados = false;
        lugar[i] = lugar.contains(0) ? 1 : 0;
      }
      agregar(
        nombre,
        lugar[i],
        n[i].replaceAll(_esPadre, '').replaceAll(_esMadre, '').trim(),
      );
    }
    for (var i = 0; i < t.length; i++) {
      if (t[i] == '-') continue;
      final destino = i < lugar.length
          ? lugar[i]
          : (lugar.isEmpty ? (i == 0 ? 0 : 1) : lugar.last);
      agregar(telefono, destino, t[i]);
    }
    if (n.isEmpty && t.isNotEmpty) identificados = false;
    return Responsables(
      padre: nombre[0],
      telefonoPadre: telefono[0],
      madre: nombre[1],
      telefonoMadre: telefono[1],
      identificados: identificados,
    );
  }

  /// Agrega "(padre)" o "(madre)", salvo que ya tenga una aclaración entre
  /// paréntesis, como "(tutor)".
  static String _rotular(String nombre, String rol) {
    final n = nombre.trim();
    return n.isEmpty || n.endsWith(')') ? n : '$n ($rol)';
  }

  /// Texto para la parte `responsable` del JSON.
  String get nombres => [
    _rotular(padre, 'padre'),
    _rotular(madre, 'madre'),
  ].where((n) => n.isNotEmpty).join(' / ');

  /// Texto para la parte `telefono` del JSON, en el orden de [nombres].
  String get telefonos {
    final lista = [
      if (padre.trim().isNotEmpty) telefonoPadre.trim(),
      if (madre.trim().isNotEmpty) telefonoMadre.trim(),
    ];
    if (lista.every((t) => t.isEmpty)) return '';
    return lista.map((t) => t.isEmpty ? '-' : t).join(' / ');
  }
}
