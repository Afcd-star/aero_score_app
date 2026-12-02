// test/shared/presentation/widgets/aero/aero_toast_accent_test.dart
import 'dart:math' as math;

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_theme.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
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

/// Guarda del acento del aviso contra su propia superficie inversa.
///
/// El defecto que esta prueba impide: el acento se elegía siempre con el
/// token de contenedor claro, sin mirar el modo, y como la superficie del
/// aviso se invierte, en oscuro el acento claro caía sobre fondo casi
/// blanco y era ilegible.
void main() {
  Future<Color> colorDelIcono(
    WidgetTester tester,
    ThemeData tema,
    IconData icono,
    void Function(BuildContext) abrir,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: tema,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => abrir(ctx),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return tester.widget<Icon>(find.byIcon(icono).last).color!;
  }

  Future<void> verificaCuatro(WidgetTester tester, ThemeData tema) async {
    final isDark = tema.brightness == Brightness.dark;
    final superficie = isDark
        ? AppColors.foregroundDark
        : AppColors.foregroundLight;

    final casos = <(IconData, void Function(BuildContext))>[
      (
        Icons.check_circle_outline,
        (c) => AeroToast.success(c, message: 'exito'),
      ),
      (Icons.error_outline, (c) => AeroToast.error(c, message: 'error')),
      (
        Icons.warning_amber_outlined,
        (c) => AeroToast.warning(c, message: 'atencion'),
      ),
      (Icons.info_outline, (c) => AeroToast.info(c, message: 'info')),
    ];

    for (final caso in casos) {
      final color = await colorDelIcono(tester, tema, caso.$1, caso.$2);
      expect(
        _razon(color, superficie),
        greaterThanOrEqualTo(4.5),
        reason: 'acento ilegitimo sobre la superficie inversa',
      );
    }
  }

  testWidgets('los cuatro acentos se leen en claro', (tester) async {
    await verificaCuatro(tester, AppTheme.light);
  });

  testWidgets('los cuatro acentos se leen en oscuro', (tester) async {
    await verificaCuatro(tester, AppTheme.dark);
  });
}
