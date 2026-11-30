// lib/src/shared/presentation/widgets/aero/aero_time_field.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/app_dimens.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:flutter/material.dart';

/// Campo de hora que abre el selector nativo con el tema de la casa.
///
/// El valor viaja como cadena de veinticuatro horas con dos dígitos por
/// componente, que es el formato de almacenamiento, y la presentación del
/// campo se formatea en doce horas con sufijo AM o PM.
///
/// Deuda declarada: la esfera del selector nativo sigue el formato de la
/// localidad, y en español es de veinticuatro horas. La bandera
/// alwaysUse24HourFormat del MediaQuery solo puede forzar veinticuatro,
/// nunca doce, así que no sirve para este caso. Forzar doce exige o una
/// localización de Material propia que devuelva formato de doce horas
/// conservando los textos en español, o un selector de hora del catálogo
/// con esfera y conmutador propios. Se resuelve en la limpieza del
/// formulario de eventos, y la guarda que lo verifique debe bombear con
/// localizaciones en español, porque con las de inglés por defecto la
/// esfera ya es de doce horas y la prueba daría confianza falsa.
///
/// Comparte geometría y relleno con la entrada de texto del catálogo, y
/// sus colores son los naturales del formulario, sin acento de marca.
class AeroTimeField extends StatelessWidget {
  /// Crea el campo con su valor y su devolución de cambio.
  const AeroTimeField({
    required this.value,
    required this.onChanged,
    super.key,
    this.hintText = 'Seleccione hora',
    this.enabled = true,
  });

  /// Hora elegida en formato HH:mm. Nula muestra la pista.
  final String? value;

  /// Aviso con la hora elegida en formato HH:mm.
  final ValueChanged<String> onChanged;

  /// Texto de pista cuando no hay hora.
  final String hintText;

  /// Si es falso, el campo no abre el selector.
  final bool enabled;

  /// Presentación en doce horas con sufijo, tolerante a formato inválido.
  String get _display {
    final parts = (value ?? '').split(':');
    if (parts.length != 2) {
      return value ?? '';
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return value ?? '';
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final shown = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final mm = minute.toString().padLeft(2, '0');
    return '$shown:$mm $period';
  }

  Future<void> _pick(BuildContext context) async {
    var initial = TimeOfDay.now();
    final parts = (value ?? '').split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        initial = TimeOfDay(hour: hour, minute: minute);
      }
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      onChanged('$hh:$mm');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final hasValue = value != null && value!.isNotEmpty;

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
              Icons.access_time,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasValue ? _display : hintText,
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
