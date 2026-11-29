// lib/src/shared/presentation/widgets/aero/aero_menu.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

/// Opción de un menú de acciones.
///
/// El valor es el identificador que vuelve en la selección, no el texto
/// visible, para que la etiqueta pueda cambiar sin romper al consumidor.
class AeroMenuItem {
  /// Crea la opción con su valor y su etiqueta.
  const AeroMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
  });

  /// Identificador que vuelve en la devolución de selección.
  final String value;

  /// Texto visible de la opción.
  final String label;

  /// Icono opcional a la izquierda de la etiqueta.
  final IconData? icon;

  /// Si es verdadero, la opción pinta con el rojo de error del esquema.
  final bool destructive;
}

/// Menú de acciones anclado a un disparador, con apariencia del catálogo.
///
/// Delega el anclaje, el cierre y la accesibilidad en el botón de menú de
/// Material, y aporta solo lo que es de la casa: superficie, borde,
/// tipografía y color semántico de las opciones. Así no se reinventa el
/// posicionamiento, que es donde fugan los overlays hechos a mano.
class AeroMenu extends StatelessWidget {
  /// Crea el menú con sus opciones, su devolución y su disparador.
  const AeroMenu({
    required this.items,
    required this.onSelected,
    required this.trigger,
    super.key,
    this.tooltip,
  });

  /// Opciones del menú, en su orden de aparición.
  final List<AeroMenuItem> items;

  /// Aviso con el valor de la opción elegida.
  final ValueChanged<String> onSelected;

  /// Widget que abre el menú al tocarse.
  final Widget trigger;

  /// Descripción corta para tooltip y lectores de pantalla.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopupMenuButton<String>(
      tooltip: tooltip,
      onSelected: onSelected,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      elevation: 8,
      itemBuilder: (context) => items
          .map(
            (item) => PopupMenuItem<String>(
              value: item.value,
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    Icon(
                      item.icon,
                      size: 18,
                      color: item.destructive
                          ? scheme.error
                          : AppColors.fuchsia,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    item.label,
                    style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                      color: item.destructive ? scheme.error : scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: trigger,
    );
  }
}
