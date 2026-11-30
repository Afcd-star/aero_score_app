// test/shared/presentation/widgets/aero/aero_date_field_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_date_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(DateTime? value) {
  return MaterialApp(
    home: Scaffold(
      body: AeroDateField(value: value, onChanged: (_) {}),
    ),
  );
}

void main() {
  testWidgets('muestra la pista cuando no hay fecha', (tester) async {
    await tester.pumpWidget(_host(null));
    expect(find.text('Seleccione fecha'), findsOneWidget);
  });

  testWidgets('muestra la fecha formateada cuando hay valor', (tester) async {
    await tester.pumpWidget(_host(DateTime(2026, 11, 20)));
    expect(find.text('20/11/2026'), findsOneWidget);
  });

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(DateTime(2026, 11, 20)));
    expect(tester.takeException(), isNull);
  });
}
