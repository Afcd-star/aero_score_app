// lib/src/features/auth/presentation/widgets/role_badge.dart
import 'dart:math' as math;

import 'package:aero_score_app/src/core/theme/theme_helpers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_role.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_badge.dart';
import 'package:flutter/material.dart';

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

/// Par opaco de contenedor y texto para una identidad de rol.
///
/// El contenedor se compone con mezcla alfa sobre la superficie indicada,
/// de modo que el resultado es opaco y su contraste no depende de lo que
/// haya detrás. El texto parte del acento y se oscurece en claro o se
/// aclara en oscuro hasta pasar el umbral de texto pequeño, con tope de
/// pasos para que la derivación siempre termine.
///
/// Sustituye al chip que apilaba el acento al quince por ciento como fondo
/// y el mismo acento al cien por cien como texto, cuya razón de contraste
/// no estaba medida y en claro rondaba 2.6 para el juez de dificultad.
({Color background, Color text}) roleIdentityPair({
  required Color accent,
  required Color surface,
  required bool isDark,
}) {
  final background = Color.alphaBlend(
    accent.withValues(alpha: 0.12),
    surface,
  );
  var text = accent;
  var pasos = 0;
  while (_razon(text, background) < 4.5 && pasos < 24) {
    text = Color.lerp(text, isDark ? Colors.white : Colors.black, 0.08)!;
    pasos++;
  }
  return (background: background, text: text);
}

/// Insignia de identidad de rol con par de contenedor y texto medido.
///
/// Vive en la funcionalidad de autenticación y no en el catálogo
/// compartido, porque el catálogo no puede importar el dominio de una
/// funcionalidad. Envuelve la insignia del catálogo y le entrega el par
/// medido por sus colores propios, en vez de duplicar su geometría.
///
/// La fuente de verdad de la identidad sigue siendo el helper de rol del
/// tema; esta pieza solo deriva el par legible a partir de ese acento.
class RoleBadge extends StatelessWidget {
  /// Crea la insignia con su rol y su talla.
  const RoleBadge({
    required this.role,
    super.key,
    this.size = BadgeSize.small,
  });

  /// Rol cuya identidad se pinta.
  final UserRole role;

  /// Talla de la insignia. Por defecto la pequeña.
  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pair = roleIdentityPair(
      accent: ThemeHelper.getRoleColor(role, context),
      surface: scheme.surfaceContainerHighest,
      isDark: scheme.brightness == Brightness.dark,
    );
    return AeroBadge(
      label: role.label,
      customColor: pair.text,
      customBackgroundColor: pair.background,
      size: size,
    );
  }
}
