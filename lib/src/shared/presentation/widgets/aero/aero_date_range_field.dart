// lib/src/shared/presentation/widgets/aero/aero_date_range_field.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_dimens.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Campo de rango de fechas que abre el selector nativo de rango.
///
/// Es a la vez disparador y resumen: muestra el rango elegido y abre el
/// selector al tocarse, de modo que el consumidor no necesita una ficha
/// aparte para abrirlo ni un contenedor aparte para resumirlo.
///
/// Comparte geometría y relleno con la entrada de texto y con los campos
/// de fecha y hora del catálogo. El selector hereda la localidad y el
/// tema de la aplicación, sin localidad cableada en la pieza.
///
/// La presentación resume el rango con día y mes abreviado en español,
/// que es lo que se lee en un filtro; el valor viaja como rango completo
/// con horas, que es lo que el consumidor compara y almacena.
class AeroDateRangeField extends StatelessWidget {
  /// Crea el campo con su rango y su devolución de cambio.
  const AeroDateRangeField({
    required this.value,
    required this.onChanged,
    super.key,
    this.hintText = 'Rango personalizado',
    this.firstDate,
    this.lastDate,
    this.enabled = true,
  });

  /// Rango elegido. Nulo muestra la pista.
  final DateTimeRange? value;

  /// Aviso con el rango elegido al aceptar en el selector.
  final ValueChanged<DateTimeRange> onChanged;

  /// Texto de pista cuando no hay rango.
  final String hintText;

  /// Primera fecha admisible. Por defecto mil novecientos.
  final DateTime? firstDate;

  /// Última fecha admisible. Por defecto dos mil cien.
  final DateTime? lastDate;

  /// Si es falso, el campo no abre el selector.
  final bool enabled;

  /// Resumen del rango con día y mes abreviado, o la pista si no hay.
  String get _display {
    final range = value;
    if (range == null) {
      return hintText;
    }
    final format = DateFormat('d MMM', 'es_ES');
    final start = format.format(range.start);
    final end = format.format(range.end);
    return '$start a $end';
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: value,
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
              Icons.date_range,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _display,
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
