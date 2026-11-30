// lib/src/shared/presentation/widgets/aero/aero_date_field.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_dimens.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Campo de fecha que abre el selector nativo con el tema de la casa.
///
/// Comparte relleno, borde, radio y altura mínima con la entrada de texto
/// del catálogo, para que un formulario mixto se vea uniforme. El
/// selector hereda el esquema de la aplicación sin inyectar primario de
/// marca, porque el blanco sobre fucsia reprueba el umbral de texto
/// pequeño y una pieza nueva no arrastra esa deuda.
class AeroDateField extends StatelessWidget {
  /// Crea el campo con su valor y su devolución de cambio.
  const AeroDateField({
    required this.value,
    required this.onChanged,
    super.key,
    this.hintText = 'Seleccione fecha',
    this.firstDate,
    this.lastDate,
    this.enabled = true,
  });

  /// Fecha elegida. Nula muestra la pista.
  final DateTime? value;

  /// Aviso con la fecha elegida al aceptar en el selector.
  final ValueChanged<DateTime> onChanged;

  /// Texto de pista cuando no hay fecha.
  final String hintText;

  /// Primera fecha admisible. Por defecto mil novecientos.
  final DateTime? firstDate;

  /// Última fecha admisible. Por defecto dos mil cien.
  final DateTime? lastDate;

  /// Si es falso, el campo no abre el selector.
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime(2100),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final hasValue = value != null;

    return InkWell(
      onTap: enabled ? () => unawaited(_pick(context)) : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppDimens.controlHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.inputDark : AppColors.inputBackgroundLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: scheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasValue ? DateFormat('dd/MM/yyyy').format(value!) : hintText,
                style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                  color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
