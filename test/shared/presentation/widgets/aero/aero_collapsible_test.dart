// test/shared/presentation/widgets/aero/aero_collapsible_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_collapsible.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({required bool expanded, VoidCallback? onToggle}) {
  return MaterialApp(
    home: Scaffold(
      body: AeroCollapsible(
        expanded: expanded,
        onToggle: onToggle ?? () {},
        header: const Text('Fecha'),
        body: const Text('Cuerpo plegable'),
      ),
    ),
  );
}

void main() {
  testWidgets('oculta el cuerpo plegado y lo muestra desplegado', (
    tester,
  ) async {
    await tester.pumpWidget(_host(expanded: false));
    expect(find.text('Cuerpo plegable'), findsNothing);
    await tester.pumpWidget(_host(expanded: true));
    await tester.pumpAndSettle();
    expect(find.text('Cuerpo plegable'), findsOneWidget);
  });

  testWidgets('avisa al pulsar la cabecera', (tester) async {
    var toques = 0;
    await tester.pumpWidget(_host(expanded: false, onToggle: () => toques++));
    await tester.tap(find.text('Fecha'));
    await tester.pump();
    expect(toques, 1);
  });

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(expanded: true));
    expect(tester.takeException(), isNull);
  });
}
