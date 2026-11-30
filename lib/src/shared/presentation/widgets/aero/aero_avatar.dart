// lib/src/shared/presentation/widgets/aero/aero_avatar.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

/// Avatar circular con la inicial del nombre sobre el degradado de marca.
///
/// No tiene soporte de imagen: la inicial es lo unico que pinta. El
/// parametro de imagen queda reservado y sin efecto.
class AeroAvatar extends StatelessWidget {
  /// Crea el avatar con el texto del que toma la inicial.
  const AeroAvatar({
    required this.fallbackText,
    super.key,
    this.radius = 20,
    this.maxInitials = 1,
    this.onTap,
  });

  /// Texto del que se toma la inicial. Vacio pinta un icono de persona.
  final String fallbackText;

  /// Radio del circulo. Por defecto veinte.
  final double radius;

  /// Cuantas letras se pintan como maximo. Por defecto una.
  ///
  /// Con dos, un monograma de una sola palabra como `AS` pinta sus dos
  /// letras, y un nombre compuesto pinta la inicial de sus dos primeras
  /// palabras. Los consumidores que no lo pasan no cambian de render.
  final int maxInitials;

  /// Accion al tocar el avatar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final widget = GestureDetector(
      onTap: onTap,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.getGlowGradient(),
        ),
        child: Center(
          child: _initials.isNotEmpty
              ? Text(
                  _initials,
                  style: AppTextStyles.baseTextTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: radius * (maxInitials > 1 ? 0.5 : 0.6),
                  ),
                )
              : const Icon(Icons.person, color: Colors.white, size: 20),
        ),
      ),
    );

    return widget;
  }

  String get _initials {
    final words = fallbackText
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) {
      return '';
    }
    final letters = <String>[];
    for (final word in words) {
      if (letters.length >= maxInitials) {
        break;
      }
      letters.add(word[0]);
    }
    if (words.length == 1) {
      final single = words.first;
      for (var i = 1; i < single.length && letters.length < maxInitials; i++) {
        letters.add(single[i]);
      }
    }
    return letters.join().toUpperCase();
  }
}
