// test/shared/presentation/widgets/aero/aero_badge_secondary_test.dart
import 'package:aero_score_app/src/core/theme/app_theme.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guardas del defecto de camuflaje de la variante secundaria.
///
/// Su relleno coincidía con el contenedor alto del esquema, que es el rol
/// de las tarjetas de usuario y de competidor, así que la insignia de
/// estado inactivo desaparecía sobre su propio fondo.
void main() {
  Future<BoxDecoration> caja(WidgetTester tester, ThemeData tema) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: tema,
        home: const Scaffold(
          body: AeroBadge(label: 'Inactivo'),
        ),
      ),
    );
    final hallado = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(AeroBadge),
            matching: find.byType(Container),
          )
          .first,
    );
    return hallado.decoration! as BoxDecoration;
  }

  testWidgets('su relleno no coincide con el contenedor alto', (tester) async {
    for (final tema in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      final deco = await caja(tester, tema);
      expect(deco.color, isNot(tema.colorScheme.surfaceContainerHighest));
    }
  });

  testWidgets('su borde es pleno, no atenuado', (tester) async {
    for (final tema in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      final deco = await caja(tester, tema);
      final borde = deco.border! as Border;
      expect(borde.top.color.a, 1.0);
    }
  });
}
