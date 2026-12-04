import 'package:aero_score_app/src/shared/presentation/widgets/aero/aero_select.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AeroSelect simple', () {
    testWidgets('no revienta la aserción cuando el valor elegido fue filtrado '
        ' de los ítems', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AeroSelect<String>(
              items: const <AeroSelectItem<String>>[
                AeroSelectItem<String>(value: 'a', label: 'Uno'),
              ],
              value: 'b',
              hint: 'Elige una opción',
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Elige una opción'), findsOneWidget);
      expect(find.text('Uno'), findsNothing);
    });

    testWidgets('pinta el valor cuando sí está entre los ítems', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AeroSelect<String>(
              items: const <AeroSelectItem<String>>[
                AeroSelectItem<String>(value: 'a', label: 'Uno'),
                AeroSelectItem<String>(value: 'b', label: 'Dos'),
              ],
              value: 'b',
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Dos'), findsWidgets);
    });
  });
}
