import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/tema.dart';
import '../modelos/inscripcion.dart';
import '../servicios/cursos.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../widgets/comunes.dart';

/// Formulario de inscripción. Sin [alumno] es un alumno nuevo; con [alumno]
/// es la reinscripción de un alumno de la gestión actual (datos precargados
/// y curso siguiente sugerido).
class FormInscripcion extends StatefulWidget {
  const FormInscripcion({
    super.key,
    required this.institucion,
    required this.gestion,
    this.alumno,
  });

  /// Nombre de la institución, que encabeza la pantalla.
  final String institucion;

  final int gestion;
  final AlumnoControl? alumno;

  @override
  State<FormInscripcion> createState() => _FormInscripcionState();
}

class _FormInscripcionState extends State<FormInscripcion> {
  late final _repo = InscripcionesRepositorio();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _ci;
  late final TextEditingController _responsable;
  late final TextEditingController _telefono;
  late final TextEditingController _domicilio;
  late final TextEditingController _cuota;
  final _observaciones = TextEditingController();

  String? _curso;
  DateTime? _fechaNac;
  bool _guardando = false;

  bool get _esAntiguo => widget.alumno != null;

  @override
  void initState() {
    super.initState();
    final a = widget.alumno;
    _nombre = TextEditingController(text: a?.nombre ?? '');
    _ci = TextEditingController();
    _responsable = TextEditingController(text: a?.responsable ?? '');
    _telefono = TextEditingController(text: a?.telefono ?? '');
    _domicilio = TextEditingController(text: a?.domicilio ?? '');
    _cuota = TextEditingController(
      text: a == null || a.cuota == 0 ? '' : a.cuota.toString(),
    );
    _curso = a?.cursoSiguiente;
  }

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _ci,
      _responsable,
      _telefono,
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
    final ins = Inscripcion(
      gestion: widget.gestion,
      tipo: _esAntiguo ? TipoInscripcion.antiguo : TipoInscripcion.nuevo,
      curso: _curso ?? '',
      nombre: _nombre.text,
      ci: _ci.text,
      fechaNacimiento: _fechaNac,
      responsable: _responsable.text,
      telefono: _telefono.text,
      domicilio: _domicilio.text,
      cuota: num.tryParse(_cuota.text.replaceAll(',', '.')) ?? 0,
      observaciones: _observaciones.text,
      cursoAnterior: a?.curso,
      numeroAnterior: a?.numero,
    );
    setState(() => _guardando = true);
    try {
      await _repo.crear(ins);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Inscripción registrada: ${ins.nombre}')),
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

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;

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

  /// Contenedor de los responsables. Se graba en la columna JSON `telefono`
  /// con sus dos partes: `[{"responsable": nombres}, {"telefono": teléfonos}]`.
  Widget _seccionResponsables() => CampoEtiquetado(
    etiqueta: 'Responsables:',
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      decoration: BoxDecoration(
        color: ColoresApp.filaPar,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ColoresApp.primario),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _campo(
              'Nombres:',
              _responsable,
              ayuda: 'Ana Pérez (madre) / Luis Soto (padre)',
              teclado: TextInputType.text,
              lineas: 3,
              validar: _requerido,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _campo(
              'Teléfonos:',
              _telefono,
              ayuda: '71234567 / 76543210',
              teclado: TextInputType.phone,
              lineas: 3,
              validar: _requerido,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _par(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 8),
      Expanded(child: b),
    ],
  );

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
            CampoEtiquetado(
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
                      child: Text('${kNombresCurso[c]}  ($c)'),
                    ),
                ],
                onChanged: (v) => setState(() => _curso = v),
                validator: (v) => v == null ? 'Elija el curso' : null,
              ),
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
            _par(
              _campo('C.I. (opcional):', _ci),
              CampoEtiquetado(
                etiqueta: 'Fecha de nacimiento:',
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
            espacio,
            _seccionResponsables(),
            espacio,
            _par(
              _campo('Domicilio:', _domicilio),
              _campo(
                'Cuota mensual Bs:',
                _cuota,
                teclado: const TextInputType.numberWithOptions(decimal: true),
                validar: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = num.tryParse(v.replaceAll(',', '.'));
                  return (n == null || n < 0) ? 'Monto no válido' : null;
                },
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
