import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_page.dart';
import '../config/tema.dart';
import '../modelos/configuracion.dart';
import '../servicios/inscripciones_repositorio.dart';
import '../widgets/comunes.dart';
import 'form_inscripcion.dart';
import 'lista_inscripciones.dart';
import 'reinscripcion.dart';

/// Menú principal, con el formato del menú de `control`.
class Inicio extends StatefulWidget {
  const Inicio({super.key, this.usuario, this.repositorio});

  /// Usuario que se muestra al pie. Por defecto, el de la sesión actual.
  final String? usuario;

  /// Solo para pruebas; por defecto usa Supabase.
  final InscripcionesRepositorio? repositorio;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  late final _repo = widget.repositorio ?? InscripcionesRepositorio();

  /// null mientras se lee la tabla `configura`.
  Configuracion? _config;

  @override
  void initState() {
    super.initState();
    _leerConfiguracion();
  }

  Future<void> _leerConfiguracion() async {
    setState(() => _config = null);
    Configuracion c;
    try {
      c = await _repo.leerConfiguracion();
    } catch (e) {
      c = Configuracion.porDefecto('No se pudo leer la tabla "configura": $e');
    }
    if (mounted) setState(() => _config = c);
  }

  Future<void> _salir(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  void _abrir(BuildContext context, Widget pantalla) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));

  @override
  Widget build(BuildContext context) {
    final config = _config;
    final correo =
        widget.usuario ??
        Supabase.instance.client.auth.currentUser?.email ??
        '';
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: ColoresApp.fondo,
            border: Border.all(color: ColoresApp.contenedor, width: 8),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  _Encabezado(gestion: config?.gestion),
                  Expanded(
                    child: config == null
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: ColoresApp.primario,
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            child: Column(
                              children: [
                                if (config.aviso != null)
                                  _Aviso(
                                    texto:
                                        '${config.aviso}\nSe usa la gestión '
                                        '${config.gestion}.',
                                    onReintentar: _leerConfiguracion,
                                  ),
                                _Seccion(
                                  titulo: 'INSCRIPCIONES',
                                  espaciado: 2,
                                  opciones: [
                                    _Opcion(
                                      titulo: 'Alumno nuevo',
                                      onTap: () => _abrir(
                                        context,
                                        FormInscripcion(
                                          institucion: config.institucion,
                                          gestion: config.gestion,
                                        ),
                                      ),
                                    ),
                                    _Opcion(
                                      titulo: 'Reinscripción (alumno antiguo)',
                                      onTap: () => _abrir(
                                        context,
                                        Reinscripcion(
                                          institucion: config.institucion,
                                          gestion: config.gestion,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _Seccion(
                                  titulo: 'C O N S U L T A S',
                                  espaciado: 3,
                                  opciones: [
                                    _Opcion(
                                      titulo: 'Lista de inscritos',
                                      onTap: () => _abrir(
                                        context,
                                        ListaInscripciones(
                                          gestion: config.gestion,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
              Positioned(
                top: 10,
                left: 12,
                child: Tooltip(
                  message: 'Cerrar sesión',
                  child: BotonPildora.exit(
                    context,
                    onTap: () => _salir(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: ColoresApp.fondo,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Text(
          correo,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: ColoresApp.subtitulo),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.gestion});

  final int? gestion;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 44, 16, 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: ColoresApp.gris)),
    ),
    child: Column(
      children: [
        const Text(
          'Institucion Educativa Cristiana',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ColoresApp.subtitulo,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'J O H N       A N D R E W S',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ColoresApp.contenedor,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'INSCRIPCIONES GESTIÓN ${gestion ?? '…'}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ColoresApp.contenedor,
            letterSpacing: 1.5,
          ),
        ),
      ],
    ),
  );
}

/// Aviso de que faltan datos en `configura`.
class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto, required this.onReintentar});

  final String texto;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFFFDAD6),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontSize: 11, color: Color(0xFF93000A)),
          ),
        ),
        TextButton(onPressed: onReintentar, child: const Text('Reintentar')),
      ],
    ),
  );
}

/// Tarjeta con encabezado azul y sus opciones.
class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.titulo,
    required this.espaciado,
    required this.opciones,
  });

  final String titulo;
  final double espaciado;
  final List<Widget> opciones;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFEBEEF0)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    ),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          color: ColoresApp.contenedor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            titulo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: espaciado,
            ),
          ),
        ),
        ...opciones,
      ],
    ),
  );
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.titulo, required this.onTap});

  final String titulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ZonaPulsable(
    onTap: onTap,
    builder: (_, encima) => AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: encima ? ColoresApp.grisClaro : Colors.transparent,
        border: const Border(bottom: BorderSide(color: ColoresApp.gris)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: encima ? ColoresApp.primario : ColoresApp.texto,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 16,
            color: encima ? ColoresApp.primario : ColoresApp.contorno,
          ),
        ],
      ),
    ),
  );
}
