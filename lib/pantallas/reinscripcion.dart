import 'package:flutter/material.dart';

import '../config/tema.dart';
import '../servicios/cursos.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../widgets/comunes.dart';
import 'form_inscripcion.dart';

/// Elige un alumno de la gestión actual (tablas de curso de `control`) para
/// reinscribirlo en la nueva gestión.
class Reinscripcion extends StatefulWidget {
  const Reinscripcion({
    super.key,
    required this.institucion,
    required this.gestion,
    this.repositorio,
  });

  final String institucion;

  final int gestion;

  /// Solo para pruebas; por defecto usa Supabase.
  final InscripcionesRepositorio? repositorio;

  @override
  State<Reinscripcion> createState() => _ReinscripcionState();
}

class _ReinscripcionState extends State<Reinscripcion> {
  late final _repo = widget.repositorio ?? InscripcionesRepositorio();
  String _curso = kCursos.first;
  String _filtro = '';
  Future<List<AlumnoControl>>? _alumnos;

  static const _columnas = [
    ColumnaTabla('Curso', ancho: 52),
    ColumnaTabla('Nº', ancho: 36),
    ColumnaTabla('Nombre Estudiante', flex: 5),
    ColumnaTabla('Cuota', ancho: 60, alinear: TextAlign.right),
    ColumnaTabla('Pasa a', flex: 3),
    ColumnaTabla('Observac.', ancho: 86),
  ];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() => setState(() {
    _alumnos = _repo.alumnosDeCurso(_curso);
  });

  void _elegir(AlumnoControl a) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FormInscripcion(
        institucion: widget.institucion,
        gestion: widget.gestion,
        alumno: a,
        repositorio: widget.repositorio,
      ),
    ),
  );

  List<Widget> _celdas(AlumnoControl a) {
    final sig = a.cursoSiguiente;
    final retirado = a.estado.toLowerCase() == 'retirado';
    return [
      Celda(codigoCurso(a.curso), color: ColoresApp.secundario, negrita: true),
      Celda('${a.numero}'),
      Celda(a.nombre),
      Celda('${a.cuota}', alinear: TextAlign.right),
      Celda(sig == null ? 'Egresa (último curso)' : kNombresCurso[sig]!),
      Celda(retirado ? 'RETIRADO' : '', color: ColoresApp.error, negrita: true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PantallaPanel(
      titulo: 'REINSCRIPCIÓN · GESTIÓN ${widget.gestion}',
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 220,
                child: CampoEtiquetado(
                  etiqueta: 'Curso actual:',
                  child: DropdownButtonFormField<String>(
                    initialValue: _curso,
                    isDense: true,
                    isExpanded: true,
                    style: estiloCampo,
                    decoration: decoracionCampo(),
                    items: [
                      for (final c in kCursos)
                        DropdownMenuItem(
                          value: c,
                          child: Text(kNombresCurso[c] ?? c),
                        ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      _curso = v;
                      _cargar();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CampoEtiquetado(
                  etiqueta: 'Buscar por nombre:',
                  child: TextField(
                    style: estiloCampo,
                    decoration: decoracionCampo(iconoInicial: Icons.search),
                    onChanged: (v) =>
                        setState(() => _filtro = v.trim().toUpperCase()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: VistaFutura<AlumnoControl>(
              futuro: _alumnos,
              onReintentar: _cargar,
              vacio: 'Sin alumnos.',
              builder: (todos) {
                final lista = todos
                    .where((a) => a.nombre.toUpperCase().contains(_filtro))
                    .toList();
                if (lista.isEmpty) return const MensajeVacio('Sin alumnos.');
                return Column(
                  children: [
                    Expanded(
                      child: TablaListado(
                        columnas: _columnas,
                        cantidad: lista.length,
                        celdas: (i) => _celdas(lista[i]),
                        onTap: (i) => lista[i].cursoSiguiente == null
                            ? null
                            : () => _elegir(lista[i]),
                      ),
                    ),
                    PieTotales(
                      titulo: 'Toque un registro para seleccionarlo',
                      detalle: '${lista.length} registro(s)',
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
