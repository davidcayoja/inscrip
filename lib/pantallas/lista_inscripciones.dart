import 'package:flutter/material.dart';

import '../config/tema.dart';
import '../modelos/inscripcion.dart';
import '../servicios/cursos.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../widgets/comunes.dart';

/// Lista de inscripciones de la gestión, con filtro por curso y cambio de
/// estado.
class ListaInscripciones extends StatefulWidget {
  const ListaInscripciones({
    super.key,
    required this.gestion,
    this.repositorio,
  });

  final int gestion;

  /// Solo para pruebas; por defecto usa Supabase.
  final InscripcionesRepositorio? repositorio;

  @override
  State<ListaInscripciones> createState() => _ListaInscripcionesState();
}

class _ListaInscripcionesState extends State<ListaInscripciones> {
  late final _repo = widget.repositorio ?? InscripcionesRepositorio();
  String? _curso; // null = todos
  Future<List<Inscripcion>>? _datos;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() => setState(() {
    _datos = _repo.listar(widget.gestion, curso: _curso);
  });

  Future<void> _cambiarEstado(Inscripcion i, String estado) async {
    try {
      await _repo.cambiarEstado(i.id!, estado);
      _cargar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  static const _columnas = [
    ColumnaTabla('Curso', ancho: 52),
    ColumnaTabla('Nº', ancho: 36),
    ColumnaTabla('Nombre Estudiante', flex: 5),
    ColumnaTabla('Tipo', ancho: 66),
    ColumnaTabla('Responsables', flex: 4),
    ColumnaTabla('Teléfonos', ancho: 80),
    ColumnaTabla('Transp.', ancho: 52),
    ColumnaTabla('Cuota', ancho: 56, alinear: TextAlign.right),
    ColumnaTabla('Estado', ancho: 96),
  ];

  static Color _colorEstado(String estado) => switch (estado) {
    'Inscrito' => const Color(0xFF15803D),
    'Anulado' => ColoresApp.error,
    _ => ColoresApp.secundario,
  };

  List<Widget> _celdas(Inscripcion i) => [
    Celda(i.codigoCurso, color: ColoresApp.secundario, negrita: true),
    Celda('${i.numero ?? ''}'),
    Celda(i.nombre),
    Celda(i.tipo.valor),
    Celda(i.responsable),
    Celda(i.telefono),
    i.usaTransporte
        ? const Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: 'Usa transporte escolar',
              child: Icon(
                Icons.directions_bus,
                size: 16,
                color: Color(0xFFF57C00),
              ),
            ),
          )
        : const Celda(''),
    Celda('${i.cuota}', alinear: TextAlign.right),
    PopupMenuButton<String>(
      tooltip: 'Cambiar estado',
      initialValue: i.estado,
      onSelected: (e) => _cambiarEstado(i, e),
      itemBuilder: (_) => [
        for (final e in kEstadosInscripcion)
          PopupMenuItem(
            value: e,
            child: Text(e, style: estiloCampo),
          ),
      ],
      child: Row(
        children: [
          Expanded(
            child: Celda(
              i.estado,
              color: _colorEstado(i.estado),
              negrita: true,
            ),
          ),
          const Icon(
            Icons.arrow_drop_down,
            size: 16,
            color: ColoresApp.contorno,
          ),
        ],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PantallaPanel(
      titulo: 'LISTA DE INSCRITOS · GESTIÓN ${widget.gestion}',
      derecha: BotonPildora(
        icono: Icons.refresh,
        texto: 'Actualizar',
        onTap: _cargar,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 220,
            child: CampoEtiquetado(
              etiqueta: 'Curso:',
              child: DropdownButtonFormField<String?>(
                initialValue: _curso,
                isDense: true,
                isExpanded: true,
                style: estiloCampo,
                decoration: decoracionCampo(),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Todos')),
                  for (final c in kCursos)
                    DropdownMenuItem(value: c, child: Text(kNombresCurso[c]!)),
                ],
                onChanged: (v) {
                  _curso = v;
                  _cargar();
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: VistaFutura<Inscripcion>(
              futuro: _datos,
              onReintentar: _cargar,
              vacio: 'Sin inscripciones.',
              ayudaError:
                  '\n\n¿Ya se creó la tabla "inscripciones"? '
                  'Ver supabase/migrations/.',
              builder: (lista) {
                final activas = lista.where((i) => i.estado != 'Anulado');
                return Column(
                  children: [
                    Expanded(
                      child: TablaListado(
                        columnas: _columnas,
                        cantidad: lista.length,
                        celdas: (n) => _celdas(lista[n]),
                      ),
                    ),
                    PieTotales(
                      titulo: 'TOTAL GENERAL:',
                      detalle:
                          '${activas.length} inscripciones activas '
                          '(${lista.length} en total)',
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
