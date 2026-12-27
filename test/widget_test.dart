import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inscrip/main.dart';

void main() {
  testWidgets('Sin configuración muestra el error en lugar del login', (
    tester,
  ) async {
    await tester.pumpWidget(
      const InscripApp(errorConfiguracion: 'Faltan datos en .env'),
    );
    expect(find.textContaining('Faltan datos en .env'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
