import 'package:flutter/material.dart';

import '../config/tema.dart';

/// Componentes visuales con el mismo formato que las pantallas de `control`.

/// Zona pulsable que avisa a [builder] si el puntero está encima.
class ZonaPulsable extends StatefulWidget {
  const ZonaPulsable({super.key, required this.onTap, required this.builder});

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool encima) builder;

  @override
  State<ZonaPulsable> createState() => _ZonaPulsableState();
}

class _ZonaPulsableState extends State<ZonaPulsable> {
  bool _encima = false;

  void _marcar(bool v) => setState(() => _encima = v);

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: widget.onTap,
      onHover: _marcar,
      onFocusChange: _marcar,
      child: widget.builder(context, _encima && widget.onTap != null),
    ),
  );
}

/// Botón redondeado con ícono y texto (Exit, Grabar.Reg., Actualizar).
class BotonPildora extends StatelessWidget {
  const BotonPildora({
    super.key,
    required this.icono,
    required this.texto,
    required this.onTap,
    this.color = const Color(0xFFE2E8F0),
    this.colorEncima = const Color(0xFFCBD5E1),
    this.colorTexto = const Color(0xFF475569),
    this.cargando = false,
  });

  /// "Exit": vuelve a la pantalla anterior, salvo que se indique [onTap].
  factory BotonPildora.exit(BuildContext context, {VoidCallback? onTap}) =>
      BotonPildora(
        icono: Icons.arrow_back,
        texto: 'Exit',
        onTap: onTap ?? () => Navigator.pop(context),
      );

  /// "Grabar.Reg." en verde.
  const BotonPildora.grabar({
    super.key,
    required this.onTap,
    this.cargando = false,
  }) : icono = Icons.save,
       texto = 'Grabar.Reg.',
       color = const Color(0xFF16A34A),
       colorEncima = const Color(0xFF15803D),
       colorTexto = Colors.white;

  final IconData icono;
  final String texto;
  final VoidCallback? onTap;
  final Color color;
  final Color colorEncima;
  final Color colorTexto;
  final bool cargando;

  @override
  Widget build(BuildContext context) => ZonaPulsable(
    onTap: onTap,
    builder: (_, encima) => AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: onTap == null ? Colors.grey : (encima ? colorEncima : color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (cargando)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                color: colorTexto,
                strokeWidth: 2,
              ),
            )
          else
            Icon(icono, color: colorTexto, size: 16),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Pantalla con el recuadro blanco de borde azul de `control` y su barra
/// superior: Exit · título · (botón opcional).
class PantallaPanel extends StatelessWidget {
  const PantallaPanel({
    super.key,
    required this.titulo,
    required this.child,
    this.encabezado,
    this.derecha,
    this.anchoMaximo = 866,
    this.ajustarAlto = false,
  });

  /// Título principal sobre la barra (nombre de la institución).
  final String? encabezado;

  final String titulo;
  final Widget child;
  final Widget? derecha;
  final double anchoMaximo;

  /// true: el recuadro mide lo que su contenido (formularios).
  /// false: ocupa todo el alto (listados con desplazamiento propio).
  final bool ajustarAlto;

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      constraints: BoxConstraints(maxWidth: anchoMaximo),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.primario, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: ajustarAlto ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (encabezado != null) TituloAdaptable(encabezado!),
          Row(
            children: [
              BotonPildora.exit(context),
              Expanded(
                child: Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    // Subtítulo mediano cuando hay encabezado.
                    fontSize: encabezado != null ? 13 : 18,
                    fontWeight: FontWeight.w800,
                    color: ColoresApp.primario,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              // Mantiene el título centrado si no hay botón a la derecha.
              derecha ?? const SizedBox(width: 72),
            ],
          ),
          const Divider(height: 16, thickness: 1.5, color: ColoresApp.linea),
          if (ajustarAlto) child else Expanded(child: child),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ajustarAlto
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: panel,
                )
              : Padding(padding: const EdgeInsets.all(8), child: panel),
        ),
      ),
    );
  }
}

/// Título centrado en una sola línea: si no entra en el ancho disponible, se
/// reduce la letra.
class TituloAdaptable extends StatelessWidget {
  const TituloAdaptable(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        texto,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: ColoresApp.primario,
          letterSpacing: -0.4,
        ),
      ),
    ),
  );
}

/// Etiqueta en azul y negrita sobre un campo, como en los formularios de
/// `control`.
class CampoEtiquetado extends StatelessWidget {
  const CampoEtiquetado({
    super.key,
    required this.etiqueta,
    required this.child,
  });

  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        etiqueta,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: ColoresApp.primario,
        ),
      ),
      const SizedBox(height: 2),
      child,
    ],
  );
}

/// Texto que se escribe dentro de los campos.
const TextStyle estiloCampo = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: ColoresApp.primario,
);

/// Decoración compacta de los campos.
InputDecoration decoracionCampo({
  String? ayuda,
  IconData? iconoFinal,
  IconData? iconoInicial,
  bool comprimido = false,
}) {
  OutlineInputBorder borde(double ancho, [Color c = ColoresApp.primario]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c, width: ancho),
      );
  Icon? icono(IconData? i) =>
      i == null ? null : Icon(i, size: 16, color: ColoresApp.primario);
  final caja = BoxConstraints(minWidth: 28, minHeight: comprimido ? 16 : 24);
  return InputDecoration(
    hintText: ayuda,
    hintStyle: const TextStyle(color: Color(0xFF9FA2A6), fontSize: 11),
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(
      horizontal: 8,
      vertical: comprimido ? 4 : 8,
    ),
    prefixIcon: icono(iconoInicial),
    prefixIconConstraints: caja,
    suffixIcon: icono(iconoFinal),
    suffixIconConstraints: caja,
    border: borde(1),
    enabledBorder: borde(1),
    focusedBorder: borde(2),
    errorBorder: borde(1, ColoresApp.error),
    focusedErrorBorder: borde(2, ColoresApp.error),
  );
}

/// Columna de una tabla: ancho fijo o proporcional ([flex]).
class ColumnaTabla {
  const ColumnaTabla(
    this.titulo, {
    this.ancho,
    this.flex = 1,
    this.alinear = TextAlign.left,
  });

  final String titulo;
  final double? ancho;
  final int flex;
  final TextAlign alinear;

  Widget ubicar(Widget hijo) {
    final celda = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: hijo,
    );
    return ancho != null
        ? SizedBox(width: ancho, child: celda)
        : Expanded(flex: flex, child: celda);
  }
}

/// Tabla con encabezado azul y filas alternadas, como los listados de
/// `control`.
class TablaListado extends StatelessWidget {
  const TablaListado({
    super.key,
    required this.columnas,
    required this.cantidad,
    required this.celdas,
    this.onTap,
  });

  final List<ColumnaTabla> columnas;
  final int cantidad;

  /// Celdas de la fila, en el orden de [columnas].
  final List<Widget> Function(int fila) celdas;

  /// Acción al pulsar la fila; null si la fila no se puede elegir.
  final VoidCallback? Function(int fila)? onTap;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: ColoresApp.linea),
    ),
    child: Column(
      children: [
        Container(
          color: ColoresApp.primario,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              for (final c in columnas)
                c.ubicar(
                  Text(
                    c.titulo,
                    textAlign: c.alinear,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: cantidad,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: ColoresApp.linea),
            itemBuilder: (_, i) {
              final hijos = celdas(i);
              return ZonaPulsable(
                onTap: onTap?.call(i),
                builder: (_, encima) => Container(
                  color: encima
                      ? ColoresApp.resaltado.withValues(alpha: 0.25)
                      : (i.isEven ? ColoresApp.filaPar : Colors.white),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      for (var n = 0; n < columnas.length; n++)
                        columnas[n].ubicar(hijos[n]),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// Texto de una celda de [TablaListado].
class Celda extends StatelessWidget {
  const Celda(
    this.texto, {
    super.key,
    this.color = ColoresApp.textoFila,
    this.negrita = false,
    this.alinear = TextAlign.left,
  });

  final String texto;
  final Color color;
  final bool negrita;
  final TextAlign alinear;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: alinear,
    style: TextStyle(
      fontSize: 11,
      fontWeight: negrita ? FontWeight.bold : FontWeight.w500,
      color: color,
    ),
  );
}

/// Pie gris de los listados.
class PieTotales extends StatelessWidget {
  const PieTotales({super.key, required this.titulo, required this.detalle});

  final String titulo;
  final String detalle;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: ColoresApp.totales,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFCFD8DC)),
    ),
    child: Row(
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: ColoresApp.primario,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detalle,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ColoresApp.primario,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Muestra el resultado de [futuro]: cargando, error con "Reintentar", vacío
/// o el contenido.
class VistaFutura<T> extends StatelessWidget {
  const VistaFutura({
    super.key,
    required this.futuro,
    required this.onReintentar,
    required this.vacio,
    required this.builder,
    this.ayudaError = '',
  });

  final Future<List<T>>? futuro;
  final VoidCallback onReintentar;
  final String vacio;
  final String ayudaError;
  final Widget Function(List<T> datos) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<T>>(
    future: futuro,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Center(
          child: CircularProgressIndicator(color: ColoresApp.primario),
        );
      }
      if (snap.hasError) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: ColoresApp.error,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  'Error: ${snap.error}$ayudaError',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ColoresApp.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onReintentar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.primario,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      final datos = snap.data!;
      return datos.isEmpty ? MensajeVacio(vacio) : builder(datos);
    },
  );
}

/// Aviso de listado sin registros.
class MensajeVacio extends StatelessWidget {
  const MensajeVacio(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ColoresApp.filaPar,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: ColoresApp.linea),
    ),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF718096),
      ),
    ),
  );
}
