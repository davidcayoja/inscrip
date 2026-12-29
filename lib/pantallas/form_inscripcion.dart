import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/tema.dart';
import '../modelos/inscripcion.dart';
import '../modelos/transporte.dart';
import '../servicios/cursos.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../servicios/responsables.dart';
import '../widgets/comunes.dart';
import 'edicion_transporte.dart';

/// Formulario de inscripción. Sin [alumno] es un alumno nuevo; con [alumno]
/// es la reinscripción de un alumno de la gestión actual (datos precargados
/// y curso siguiente sugerido).
class FormInscripcion extends StatefulWidget {
  const FormInscripcion({
    super.key,
    required this.institucion,
    required this.gestion,
    this.alumno,
    this.repositorio,
  });

  /// Nombre de la institución, que encabeza la pantalla.
  final String institucion;

  final int gestion;
  final AlumnoControl? alumno;

  /// Solo para pruebas; por defecto usa Supabase.
  final InscripcionesRepositorio? repositorio;

  @override
  State<FormInscripcion> createState() => _FormInscripcionState();
}

class _FormInscripcionState extends State<FormInscripcion> {
  late final _repo = widget.repositorio ?? InscripcionesRepositorio();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _ci;
  late final TextEditingController _padre;
  late final TextEditingController _telPadre;
  late final TextEditingController _madre;
  late final TextEditingController _telMadre;
  late final TextEditingController _domicilio;
  late final TextEditingController _cuota;
  final _telAlumno = TextEditingController();
  final _observaciones = TextEditingController();

  String? _curso;
  DateTime? _fechaNac;

  /// null si el alumno no usará transporte escolar.
  DatosTransporte? _transporte;

  /// Número que le tocará al alumno en [_curso]; null si aún no se sabe.
  int? _numero;
  String? _errorNumero;
  bool _guardando = false;

  /// Los datos de control no dicen quién es el padre y quién la madre.
  bool _revisarResponsables = false;

  bool get _esAntiguo => widget.alumno != null;

  @override
  void initState() {
    super.initState();
    final a = widget.alumno;
    _nombre = TextEditingController(text: a?.nombre ?? '');
    _ci = TextEditingController();
    final r = Responsables.desdeTextos(a?.responsable ?? '', a?.telefono ?? '');
    _padre = TextEditingController(text: r.padre);
    _telPadre = TextEditingController(text: r.telefonoPadre);
    _madre = TextEditingController(text: r.madre);
    _telMadre = TextEditingController(text: r.telefonoMadre);
    _revisarResponsables = !r.identificados;
    _domicilio = TextEditingController(text: a?.domicilio ?? '');
    _cuota = TextEditingController(
      text: a == null || a.cuota == 0 ? '' : a.cuota.toString(),
    );
    _curso = a?.cursoSiguiente;
    _calcularNumero();
  }

  /// Muestra el siguiente número del curso elegido. El definitivo se asigna
  /// al grabar, por si otra persona inscribe a la vez.
  Future<void> _calcularNumero() async {
    final curso = _curso;
    if (curso == null) return;
    int? numero;
    String? error;
    try {
      numero = await _repo.siguienteNumero(widget.gestion, curso);
    } catch (e) {
      error = '$e';
    }
    // Se ignora si mientras tanto se eligió otro curso.
    if (!mounted || curso != _curso) return;
    setState(() {
      _numero = numero;
      _errorNumero = error;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _ci,
      _telAlumno,
      _padre,
      _telPadre,
      _madre,
      _telMadre,
      _domicilio,
      _cuota,
      _observaciones,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final f = await showDatePicker(
      context: context,
      initialDate: _fechaNac ?? DateTime(hoy.year - 6),
      firstDate: DateTime(hoy.year - 25),
      lastDate: hoy,
    );
    if (f != null) setState(() => _fechaNac = f);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final a = widget.alumno;
    final resp = Responsables(
      padre: _padre.text,
      telefonoPadre: _telPadre.text,
      madre: _madre.text,
      telefonoMadre: _telMadre.text,
    );
    final ins = Inscripcion(
      gestion: widget.gestion,
      tipo: _esAntiguo ? TipoInscripcion.antiguo : TipoInscripcion.nuevo,
      curso: _curso ?? '',
      nombre: _nombre.text,
      ci: _ci.text,
      fechaNacimiento: _fechaNac,
      telefonoAlumno: _telAlumno.text,
      responsable: resp.nombres,
      telefono: resp.telefonos,
      domicilio: _domicilio.text,
      transporte: _transporte,
      cuota: num.tryParse(_cuota.text.replaceAll(',', '.')) ?? 0,
      observaciones: _observaciones.text,
      cursoAnterior: a?.curso,
      numeroAnterior: a?.numero,
    );
    setState(() => _guardando = true);
    try {
      final creada = await _repo.crear(ins);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Inscripción registrada: ${creada.nombre} · '
            '${creada.codigoCurso} Nº ${creada.numero}',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text('No se pudo guardar: $e'),
        ),
      );
    }
  }

  Widget _campo(
    String etiqueta,
    TextEditingController controlador, {
    String? ayuda,
    TextInputType? teclado,
    TextCapitalization mayusculas = TextCapitalization.none,
    int lineasMinimas = 1,
    int lineas = 1,
    String? Function(String?)? validar,
  }) => CampoEtiquetado(
    etiqueta: etiqueta,
    child: TextFormField(
      controller: controlador,
      keyboardType: teclado,
      textCapitalization: mayusculas,
      minLines: lineasMinimas,
      maxLines: lineas,
      style: estiloCampo,
      decoration: decoracionCampo(ayuda: ayuda, comprimido: true),
      validator: validar,
    ),
  );

  static bool _vacio(TextEditingController c) => c.text.trim().isEmpty;

  /// Basta con el padre o la madre, pero no un teléfono sin nombre.
  String? _validarNombre(
    TextEditingController nombre,
    TextEditingController telefono,
  ) {
    if (!_vacio(nombre)) return null;
    if (!_vacio(telefono)) return 'Falta el nombre';
    return nombre == _padre && _vacio(_madre) && _vacio(_telMadre)
        ? 'Obligatorio'
        : null;
  }

  /// Al menos uno de los dos debe tener teléfono.
  String? _validarTelefono(TextEditingController telefono) {
    if (!_vacio(_telPadre) || !_vacio(_telMadre)) return null;
    final donde = _vacio(_padre) && !_vacio(_madre) ? _telMadre : _telPadre;
    return telefono == donde ? 'Obligatorio' : null;
  }

  Widget _filaResponsable(
    String ayuda,
    TextEditingController nombre,
    TextEditingController telefono,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 3,
        child: TextFormField(
          controller: nombre,
          style: estiloCampo,
          decoration: decoracionCampo(ayuda: 'Nombre $ayuda', comprimido: true),
          validator: (_) => _validarNombre(nombre, telefono),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: TextFormField(
          controller: telefono,
          keyboardType: TextInputType.phone,
          style: estiloCampo,
          decoration: decoracionCampo(
            ayuda: 'Teléfono $ayuda',
            comprimido: true,
          ),
          validator: (_) => _validarTelefono(telefono),
        ),
      ),
    ],
  );

  /// Contenedor de los responsables: una línea para el padre y otra para la
  /// madre. Se graba en las dos partes del JSON `telefono` (ver
  /// [Responsables]).
  Widget _seccionResponsables() => CampoEtiquetado(
    etiqueta: 'Responsables:',
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      decoration: BoxDecoration(
        color: ColoresApp.fondoAzul,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ColoresApp.primario),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(flex: 3, child: Text('Nombres:', style: estiloCampo)),
              SizedBox(width: 8),
              Expanded(flex: 2, child: Text('Teléfonos:', style: estiloCampo)),
            ],
          ),
          const SizedBox(height: 2),
          _filaResponsable('del padre', _padre, _telPadre),
          const SizedBox(height: 4),
          _filaResponsable('de la madre', _madre, _telMadre),
          if (_revisarResponsables)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Los datos anteriores no indican quién es el padre y quién la '
                'madre. Revise: primera línea, padre; segunda, madre.',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF93000A),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  /// Número del alumno, calculado (no se escribe).
  Widget _campoNumero() {
    final texto = _curso == null
        ? '—'
        : _errorNumero != null
        ? 'Sin dato'
        : _numero?.toString() ?? '…';
    return CampoEtiquetado(
      etiqueta: 'Nº de alumno:',
      child: Tooltip(
        message: _errorNumero == null
            ? 'Siguiente número del curso'
            : 'No se pudo calcular: $_errorNumero',
        child: InputDecorator(
          decoration: decoracionCampo(
            comprimido: true,
          ).copyWith(fillColor: ColoresApp.gris),
          child: Text(
            texto,
            style: _errorNumero == null
                ? estiloCampo
                : estiloCampo.copyWith(color: ColoresApp.error),
          ),
        ),
      ),
    );
  }

  Future<void> _editarTransporte() async {
    final r = await mostrarEdicionTransporte(
      context,
      repositorio: _repo,
      nombre: normalizarNombre(_nombre.text),
      domicilio: _domicilio.text.trim(),
      actual: _transporte,
    );
    if (r == null || !mounted) return;
    setState(() {
      _transporte = r.transporte;
      _domicilio.text = r.domicilio;
    });
  }

  /// Botón naranja que abre la edición de transporte; queda en naranja fuerte
  /// si el alumno usa el transporte escolar.
  Widget _botonTransporte() {
    const color = ColoresApp.primario;
    final usa = _transporte != null;
    return CampoEtiquetado(
      etiqueta: 'Transporte:',
      child: Semantics(
        toggled: usa,
        child: Tooltip(
          message: usa
              ? 'Usa transporte escolar. Pulse para ver o quitar.'
              : 'Pulse si el alumno usará transporte escolar.',
          child: ZonaPulsable(
            onTap: _editarTransporte,
            builder: (_, encima) => AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: usa ? const Color(0xFFF57C00) : const Color(0xFFFFE0B2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: ColoresApp.primario,
                  width: encima ? 2 : 1,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(
                      usa ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 14,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.directions_bus, size: 18, color: color),
                    const SizedBox(width: 4),
                    Text(
                      'Uso Transporte',
                      style: estiloCampo.copyWith(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.alumno;
    const espacio = SizedBox(height: 4);
    return PantallaPanel(
      encabezado: widget.institucion,
      titulo: _esAntiguo
          ? 'Reinscripción Alumno Antiguo\nGestión ${widget.gestion}'
          : 'Inscripciones Alumno Nuevo\nGestión ${widget.gestion}',
      anchoMaximo: 520,
      ajustarAlto: true,
      derecha: BotonPildora.grabar(
        onTap: _guardando ? null : _guardar,
        cargando: _guardando,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (a != null) ...[
              CampoEtiquetado(
                etiqueta: 'Gestión actual:',
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: ColoresApp.gris,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: ColoresApp.primario),
                  ),
                  child: Text(
                    '${a.nombre}\n${kNombresCurso[a.curso] ?? a.curso}'
                    ' · N° ${a.numero}'
                    '${a.estado.isEmpty ? '' : ' · ${a.estado}'}',
                    style: estiloCampo.copyWith(color: ColoresApp.subtitulo),
                  ),
                ),
              ),
              espacio,
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: CampoEtiquetado(
                    etiqueta: 'Curso a inscribir:',
                    child: DropdownButtonFormField<String>(
                      initialValue: _curso,
                      isDense: true,
                      isExpanded: true,
                      style: estiloCampo,
                      iconSize: 16,
                      decoration: decoracionCampo(comprimido: true),
                      hint: const Text('Elija el curso', style: estiloCampo),
                      items: [
                        for (final c in kCursos)
                          DropdownMenuItem(
                            value: c,
                            child: Text(
                              '${kNombresCurso[c]}  ($c)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        setState(() {
                          _curso = v;
                          _numero = null;
                          _errorNumero = null;
                        });
                        _calcularNumero();
                      },
                      validator: (v) => v == null ? 'Elija el curso' : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _campoNumero()),
              ],
            ),
            espacio,
            _campo(
              'Apellidos y nombres del alumno:',
              _nombre,
              mayusculas: TextCapitalization.characters,
              validar: (v) => (v == null || v.trim().length < 5)
                  ? 'Escriba el nombre completo'
                  : null,
            ),
            espacio,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _campo('C.I.:', _ci)),
                const SizedBox(width: 8),
                Expanded(
                  child: CampoEtiquetado(
                    etiqueta: 'Fecha nacim.:',
                    child: InkWell(
                      onTap: _elegirFecha,
                      child: InputDecorator(
                        decoration: decoracionCampo(
                          iconoFinal: Icons.calendar_today,
                          comprimido: true,
                        ),
                        child: Text(
                          _fechaNac == null
                              ? '—'
                              : DateFormat('dd/MM/yyyy').format(_fechaNac!),
                          style: estiloCampo,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _campo(
                    'Teléfono alumno:',
                    _telAlumno,
                    teclado: TextInputType.phone,
                  ),
                ),
              ],
            ),
            espacio,
            _seccionResponsables(),
            espacio,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _campo('Domicilio:', _domicilio)),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: _campo(
                    'Cuota Bs:',
                    _cuota,
                    teclado: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validar: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = num.tryParse(v.replaceAll(',', '.'));
                      return (n == null || n < 0) ? 'Monto no válido' : null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(flex: 4, child: _botonTransporte()),
              ],
            ),
            if (_transporte case final t?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Transporte: ${t.resumen}',
                  style: estiloCampo.copyWith(fontSize: 11),
                ),
              ),
            espacio,
            _campo(
              'Observaciones:',
              _observaciones,
              lineasMinimas: 2,
              lineas: 4,
            ),
          ],
        ),
      ),
    );
  }
}
