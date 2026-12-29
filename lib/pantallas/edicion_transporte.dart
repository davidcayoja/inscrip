import 'package:flutter/material.dart';

import '../config/tema.dart';
import '../modelos/transporte.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../widgets/comunes.dart';

/// Lo que se decidió en la ventana. [transporte] es null si se quitó.
typedef ResultadoTransporte = ({String domicilio, DatosTransporte? transporte});

/// Abre la ventana "EDICIÓN TRANSPORTE ALUMNO", igual a la de `admin`
/// (`mantablas/registro_trans.dart`). No graba en la base: devuelve los datos
/// para guardarlos con la inscripción, o null si se deshizo la edición.
Future<ResultadoTransporte?> mostrarEdicionTransporte(
  BuildContext context, {
  required InscripcionesRepositorio repositorio,
  required String nombre,
  required String domicilio,
  DatosTransporte? actual,
}) => showDialog<ResultadoTransporte>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EdicionTransporte(
    repositorio: repositorio,
    nombre: nombre,
    domicilio: domicilio,
    actual: actual,
  ),
);

class _EdicionTransporte extends StatefulWidget {
  const _EdicionTransporte({
    required this.repositorio,
    required this.nombre,
    required this.domicilio,
    required this.actual,
  });

  final InscripcionesRepositorio repositorio;
  final String nombre;
  final String domicilio;
  final DatosTransporte? actual;

  @override
  State<_EdicionTransporte> createState() => _EdicionTransporteState();
}

class _EdicionTransporteState extends State<_EdicionTransporte> {
  late final _domicilio = TextEditingController(text: widget.domicilio);
  // Como en admin: si no hay lugar, se propone el domicilio.
  late final _lugar = TextEditingController(
    text: widget.actual?.lugar ?? widget.domicilio,
  );
  late final _cuota = TextEditingController(
    text: (widget.actual?.cuota ?? 0) == 0 ? '' : '${widget.actual!.cuota}',
  );
  late final _conductor = TextEditingController(
    text: widget.actual?.conductor ?? '',
  );

  /// null mientras se lee la tabla `conductores`.
  OpcionesTransporte? _opciones;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarOpciones();
  }

  @override
  void dispose() {
    for (final c in [_domicilio, _lugar, _cuota, _conductor]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cargarOpciones() async {
    OpcionesTransporte opciones;
    String? error;
    try {
      opciones = await widget.repositorio.opcionesTransporte();
    } catch (e) {
      opciones = const OpcionesTransporte();
      error = 'No se pudo leer la lista de conductores: $e';
    }
    if (!mounted) return;
    setState(() {
      _opciones = opciones;
      _error = error;
    });
  }

  void _grabar() {
    final texto = _cuota.text.trim().replaceAll(',', '.');
    final cuota = texto.isEmpty ? 0 : num.tryParse(texto);
    // La columna `cuotatrans` es integer.
    if (cuota == null || cuota < 0 || cuota != cuota.roundToDouble()) {
      setState(
        () => _error = 'La cuota de transporte debe ser un número entero.',
      );
      return;
    }
    final datos = DatosTransporte(
      lugar: _lugar.text.trim(),
      cuota: cuota.round(),
      conductor: _conductor.text.trim(),
    );
    if (datos.resumen.isEmpty) {
      setState(() => _error = 'Escriba el lugar, la cuota o el conductor.');
      return;
    }
    Navigator.pop<ResultadoTransporte>(context, (
      domicilio: _domicilio.text.trim(),
      transporte: datos,
    ));
  }

  void _quitar() => Navigator.pop<ResultadoTransporte>(context, (
    domicilio: _domicilio.text.trim(),
    transporte: null,
  ));

  Widget _fila(String etiqueta, Widget campo, {Widget? lista}) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        SizedBox(width: 82, child: Text(etiqueta, style: estiloCampo)),
        Expanded(child: campo),
        SizedBox(width: 32, height: 28, child: lista),
      ],
    ),
  );

  Widget _texto(
    TextEditingController c, {
    String? ayuda,
    bool numero = false,
  }) => TextField(
    controller: c,
    keyboardType: numero
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    style: estiloCampo,
    decoration: decoracionCampo(ayuda: ayuda, comprimido: true),
  );

  Widget _lista(
    String ayuda,
    List<String>? valores,
    TextEditingController destino,
  ) => PopupMenuButton<String>(
    padding: EdgeInsets.zero,
    tooltip: ayuda,
    constraints: const BoxConstraints(minWidth: 180, maxHeight: 320),
    icon: const Icon(
      Icons.arrow_drop_down_circle,
      size: 20,
      color: ColoresApp.secundario,
    ),
    onSelected: (v) => destino.text = v,
    itemBuilder: (_) => valores == null || valores.isEmpty
        ? [
            PopupMenuItem(
              enabled: false,
              child: Text(
                valores == null ? 'Cargando…' : 'Sin datos disponibles',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ]
        : [
            for (final v in valores)
              PopupMenuItem(
                value: v,
                height: 36,
                child: Text(v, style: estiloCampo),
              ),
          ],
  );

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: ColoresApp.secundario, width: 1.5),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'EDICIÓN TRANSPORTE ALUMNO',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: ColoresApp.primario,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.undo,
                    size: 18,
                    color: Color(0xFFD32F2F),
                  ),
                  tooltip: 'Deshacer / Cancelar edición',
                ),
                BotonPildora(
                  icono: Icons.edit_sharp,
                  texto: 'Graba',
                  onTap: _grabar,
                  color: ColoresApp.secundario,
                  colorEncima: ColoresApp.primario,
                  colorTexto: Colors.white,
                ),
              ],
            ),
            const Divider(height: 8),
            _fila(
              'Nombre:',
              InputDecorator(
                decoration: decoracionCampo(
                  comprimido: true,
                ).copyWith(fillColor: ColoresApp.gris),
                child: Text(
                  widget.nombre.isEmpty ? '—' : widget.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: estiloCampo,
                ),
              ),
            ),
            _fila('Domicilio:', _texto(_domicilio)),
            _fila(
              'Lugar:',
              _texto(_lugar),
              lista: _lista(
                'Seleccionar lugar / destino',
                _opciones?.destinos,
                _lugar,
              ),
            ),
            _fila('Cuota Trans:', _texto(_cuota, ayuda: '0', numero: true)),
            _fila(
              'Conductor:',
              _texto(_conductor),
              lista: _lista(
                'Seleccionar conductor',
                _opciones?.conductores,
                _conductor,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.error,
                  ),
                ),
              ),
            if (widget.actual != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _quitar,
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Quitar transporte'),
                  style: TextButton.styleFrom(
                    foregroundColor: ColoresApp.error,
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
