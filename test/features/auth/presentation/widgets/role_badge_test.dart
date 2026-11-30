// test/features/auth/presentation/widgets/role_badge_test.dart
import 'dart:math' as math;

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_theme.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/presentation/widgets/'
    'role_badge.dart';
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

void main() {
  const claros = <Color>[
    AppColors.roleAdminLight,
    AppColors.roleJudgePrincipalLight,
    AppColors.roleJudgeALight,
    AppColors.roleJudgeDLight,
    AppColors.roleJudgeELight,
    AppColors.roleCoachLight,
    AppColors.roleOrganizerLight,
    AppColors.roleViewerLight,
    AppColors.roleUnknownLight,
  ];
  const oscuros = <Color>[
    AppColors.roleAdminDark,
    AppColors.roleJudgePrincipalDark,
    AppColors.roleJudgeADark,
    AppColors.roleJudgeDDark,
    AppColors.roleJudgeEDark,
    AppColors.roleCoachDark,
    AppColors.roleOrganizerDark,
    AppColors.roleViewerDark,
    AppColors.roleUnknownDark,
  ];

  test('los dieciocho pares de identidad pasan el umbral de texto', () {
    for (final acento in claros) {
      final par = roleIdentityPair(
        accent: acento,
        surface: AppTheme.light.colorScheme.surfaceContainerHighest,
        isDark: false,
      );
      expect(_razon(par.text, par.background), greaterThanOrEqualTo(4.5));
    }
    for (final acento in oscuros) {
      final par = roleIdentityPair(
        accent: acento,
        surface: AppTheme.dark.colorScheme.surfaceContainerHighest,
        isDark: true,
      );
      expect(_razon(par.text, par.background), greaterThanOrEqualTo(4.5));
    }
  });

  test('el contenedor derivado es opaco, sin alfa apilado', () {
    final par = roleIdentityPair(
      accent: AppColors.roleJudgeDLight,
      surface: AppTheme.light.colorScheme.surfaceContainerHighest,
      isDark: false,
    );
    expect(par.background.a, 1.0);
  });

  testWidgets('pinta la etiqueta del rol', (tester) async {
    final rol = UserRole.values.firstWhere((r) => r.isKnown);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: RoleBadge(role: rol)),
      ),
    );
    expect(find.text(rol.label), findsOneWidget);
  });
}
