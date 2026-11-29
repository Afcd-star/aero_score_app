// test/shared/presentation/widgets/aero/aero_menu_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(List<AeroMenuItem> items, ValueChanged<String> onSelected) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: AeroMenu(
          items: items,
          onSelected: onSelected,
          trigger: const Icon(Icons.more_vert),
        ),
      ),
    ),
  );
}

void main() {
  const items = <AeroMenuItem>[
    AeroMenuItem(value: 'edit', label: 'Editar', icon: Icons.edit_outlined),
    AeroMenuItem(
      value: 'delete',
      label: 'Eliminar',
      icon: Icons.delete_outline,
      destructive: true,
    ),
  ];

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(items, (_) {}));
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
  });

  testWidgets('abre y devuelve el valor elegido', (tester) async {
    String? elegido;
    await tester.pumpWidget(_host(items, (v) => elegido = v));
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar'), findsOneWidget);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(elegido, 'delete');
  });
}
