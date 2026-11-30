// lib/src/shared/presentation/widgets/aero/aero_collapsible.dart
import 'package:flutter/material.dart';

/// Seccion plegable controlada, con cabecera pulsable y cuerpo animado.
///
/// El estado de pliegue lo posee el consumidor, igual que en la barra de
/// filtros, para que pueda abrirse o cerrarse desde fuera, por ejemplo al
/// elegir un rango personalizado. La pieza no impone superficie propia:
/// aporta estructura, chevron rotado y animacion de tamano, para que viva
/// dentro de tarjetas y secciones sin duplicar fondo.
class AeroCollapsible extends StatelessWidget {
  /// Crea la seccion con su cabecera, su cuerpo y su estado de pliegue.
  const AeroCollapsible({
    required this.header,
    required this.body,
    required this.expanded,
    required this.onToggle,
    super.key,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  /// Contenido siempre visible que ademas abre y cierra el cuerpo.
  final Widget header;

  /// Contenido que aparece solo cuando la seccion esta desplegada.
  final Widget body;

  /// Si es verdadero, el cuerpo esta visible.
  final bool expanded;

  /// Aviso al pulsar la cabecera.
  final VoidCallback onToggle;

  /// Duracion de la animacion de tamano y del chevron.
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(child: header),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: animationDuration,
                  child: Icon(
                    Icons.expand_more,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedSize(
              duration: animationDuration,
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: expanded ? body : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
