// test/shared/presentation/widgets/aero/aero_segmented_control_test.dart
import 'dart:math' as math;

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _canal(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminancia(Color c) =>
    0.2126 * _canal(c.r) + 0.7152 * _canal(c.g) + 0.0722 * _canal(c.b);

double _razon(Color a, Color b) {
  final x = _luminancia(a);
  final y = _luminancia(b);
  final mayor = x > y ? x : y;
  final menor = x > y ? y : x;
  return (mayor + 0.05) / (menor + 0.05);
}

Widget _host(
  int selected,
  ValueChanged<int>? onChanged, {
  AeroSegmentedVariant variant = AeroSegmentedVariant.brand,
}) {
  return MaterialApp(
    home: Scaffold(
      body: AeroSegmentedControl(
        options: const ['Sistema', 'Claro', 'Oscuro'],
        selectedIndex: selected,
        onChanged: onChanged ?? (_) {},
        variant: variant,
      ),
    ),
  );
}

void main() {
  testWidgets('pinta todas las opciones', (tester) async {
    await tester.pumpWidget(_host(0, null));
    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Oscuro'), findsOneWidget);
  });

  testWidgets('devuelve el índice tocado', (tester) async {
    int? tocado;
    await tester.pumpWidget(_host(0, (i) => tocado = i));
    await tester.tap(find.text('Oscuro'));
    await tester.pump();
    expect(tocado, 2);
  });

  test('la tinta del activo pasa el umbral sobre marca', () {
    expect(
      _razon(AppColors.primaryLight, AppColors.fuchsia),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('el blanco sobre marca reprueba, y por eso no se usa', () {
    expect(_razon(Colors.white, AppColors.fuchsia), lessThan(4.5));
  });

  testWidgets('la variante neutral no usa marca', (tester) async {
    await tester.pumpWidget(
      _host(1, null, variant: AeroSegmentedVariant.neutral),
    );
    final segmentos = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    for (final s in segmentos) {
      final deco = s.decoration as BoxDecoration?;
      expect(deco?.color, isNot(AppColors.fuchsia));
    }
  });

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(2, null));
    expect(tester.takeException(), isNull);
  });
}
