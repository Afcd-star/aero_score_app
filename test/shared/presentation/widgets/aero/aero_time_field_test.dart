// test/shared/presentation/widgets/aero/aero_time_field_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_time_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(String? value) {
  return MaterialApp(
    home: Scaffold(
      body: AeroTimeField(value: value, onChanged: (_) {}),
    ),
  );
}

void main() {
  testWidgets('muestra la pista cuando no hay hora', (tester) async {
    await tester.pumpWidget(_host(null));
    expect(find.text('Seleccione hora'), findsOneWidget);
  });

  testWidgets('formatea la tarde en doce horas con sufijo', (tester) async {
    await tester.pumpWidget(_host('18:15'));
    expect(find.text('6:15 PM'), findsOneWidget);
  });

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host('00:05'));
    expect(tester.takeException(), isNull);
    expect(find.text('12:05 AM'), findsOneWidget);
  });
}
