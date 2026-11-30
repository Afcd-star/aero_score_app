// lib/src/shared/presentation/widgets/aero/aero_section_card.dart
import 'package:flutter/material.dart';

/// Contenedor de seccion, con superficie, radio y sombra de la casa.
///
/// Pieza generica de superficie: no conoce ningun modulo y solo envuelve
/// un hijo. La superficie sale del esquema de tema, no de un ternario de
/// brillo, conforme a la norma de la casa. Su rol es el de superficie
/// base, de modo que los elementos de lista, que salen del contenedor
/// alto, se separan de ella en ambos modos.
class AeroSectionCard extends StatelessWidget {
  /// Crea el contenedor con su hijo y su geometria opcional.
  const AeroSectionCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 16,
  });

  /// Contenido que envuelve la seccion.
  final Widget child;

  /// Relleno interior. Por defecto veinte en todos los lados.
  final EdgeInsetsGeometry? padding;

  /// Radio de las esquinas. Por defecto dieciseis.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
