// lib/src/shared/presentation/widgets/aero/aero_segmented_control.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_dimens.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

/// Tratamientos de color del conmutador segmentado.
enum AeroSegmentedVariant {
  /// Activo cromático de marca con tinta profunda. Sirve sobre cualquier
  /// contenedor, incluida la superficie, porque no coincide con ningún
  /// tono neutral. Contraste medido de 6.55 sobre fucsia.
  brand,

  /// Activo en la superficie del esquema con texto normal. Solo sirve
  /// sobre un contenedor de rol alto: sobre una tarjeta de superficie se
  /// camufla, defecto medido en el acceso.
  neutral,
}

/// Conmutador de modo con segmentos de ancho igual y efecto inmediato.
///
/// Se diferencia de la barra de filtros en el rol: la barra filtra
/// conjuntos de datos con fichas desplazables y muchos valores, mientras
/// este control conmuta el modo de una pantalla con opciones fijas que no
/// se desplazan.
///
/// Es controlado: el índice activo lo decide el consumidor y la
/// devolución entrega el índice tocado sin alternar a ciegas.
///
/// La variante es obligatoria a propósito, porque el tratamiento neutral
/// tiene una precondición de contenedor y un valor por defecto la
/// escondería. El borde exterior y los divisores delimitan el área de
/// acción de cada segmento en ambas variantes, y los divisores junto al
/// activo se ocultan porque su relleno ya delimita.
class AeroSegmentedControl extends StatelessWidget {
  /// Crea el conmutador con sus opciones, su índice y su variante.
  const AeroSegmentedControl({
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    required this.variant,
    super.key,
  });

  /// Etiquetas de las opciones, en su orden de aparición.
  final List<String> options;

  /// Índice de la opción activa. Menos uno no marca ninguna.
  final int selectedIndex;

  /// Aviso con el índice tocado, activo o no.
  final ValueChanged<int> onChanged;

  /// Tratamiento de color del segmento activo.
  final AeroSegmentedVariant variant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = variant == AeroSegmentedVariant.brand;
    final children = <Widget>[];

    for (var i = 0; i < options.length; i++) {
      if (i > 0 && i != selectedIndex && i - 1 != selectedIndex) {
        children.add(
          Container(width: 1, height: 20, color: scheme.outlineVariant),
        );
      }
      final active = i == selectedIndex;
      children.add(
        Expanded(
          child: Semantics(
            button: true,
            selected: active,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  // Primitiva legítima: el inactivo deja ver la pista.
                  color: active
                      ? (brand ? AppColors.fuchsia : scheme.surface)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  options[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.baseTextTheme.labelLarge?.copyWith(
                    color: active
                        ? (brand ? AppColors.primaryLight : scheme.onSurface)
                        : scheme.onSurfaceVariant,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: AppDimens.controlHeight,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(children: children),
    );
  }
}
