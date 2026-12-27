import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/login_page.dart';
import 'config/app_config.dart';
import 'config/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Mismas credenciales que `control` (mismo proyecto Supabase).
  String? error;
  try {
    await dotenv.load(fileName: '.env');
    final url = dotenv.env['SUPABASE_URL'];
    final key = dotenv.env['SUPABASE_ANON_KEY'];
    if (url == null || url.isEmpty || key == null || key.isEmpty) {
      error = 'Faltan SUPABASE_URL o SUPABASE_ANON_KEY en .env';
    } else {
      await Supabase.initialize(url: url, publishableKey: key);
    }
  } catch (e) {
    error = 'No se pudo cargar la configuración (.env): $e';
  }

  runApp(InscripApp(errorConfiguracion: error));
}

class InscripApp extends StatelessWidget {
  const InscripApp({super.key, this.errorConfiguracion});

  /// Si no es null, la app muestra este error en lugar del login.
  final String? errorConfiguracion;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AppConfig.tituloApp} - ${AppConfig.nombreColegio}',
      debugShowCheckedModeBanner: false,
      theme: temaApp(),
      home: errorConfiguracion != null
          ? _PantallaError(errorConfiguracion!)
          : const LoginPage(),
    );
  }
}

class _PantallaError extends StatelessWidget {
  const _PantallaError(this.mensaje);
  final String mensaje;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          '$mensaje\n\nCopie .env.example a .env con los datos de Supabase '
          'del proyecto control.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: ColoresApp.error),
        ),
      ),
    ),
  );
}
