import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inscrip/servicios/inscripciones_repositorio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Pide el siguiente número a un servidor local que responde [cuerpo].
Future<int> pedir(int estado, Object cuerpo) async {
  final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  servidor.listen((r) {
    r.response
      ..statusCode = estado
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(cuerpo))
      ..close();
  });
  final cliente = SupabaseClient(
    'http://127.0.0.1:${servidor.port}',
    'clave',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  try {
    return await InscripcionesRepositorio(
      cliente,
    ).siguienteNumero(2027, 'KINDER');
  } finally {
    await cliente.dispose();
    await servidor.close(force: true);
  }
}

void main() {
  test('sin alumnos en el curso empieza en 1', () async {
    expect(await pedir(200, []), 1);
  });

  test('sigue al último número registrado', () async {
    final filas = [
      {'numero': 4},
    ];
    expect(await pedir(200, filas), 5);
  });

  test('si la tabla aún no existe, empieza en 1', () async {
    expect(await pedir(404, {'code': 'PGRST205', 'message': 'x'}), 1);
  });

  test('otro error no se disfraza de número 1', () async {
    expect(
      pedir(403, {'code': '42501', 'message': 'sin permiso'}),
      throwsA(isA<PostgrestException>()),
    );
  });
}
