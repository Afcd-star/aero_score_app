// lib/src/shared/presentation/widgets/aero/aero_toast.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Semánticas del aviso temporal.
///
/// El llamador declara la semántica y la pieza resuelve el color, de modo
/// que ningún consumidor pueda entregar un token del modo equivocado.
enum _ToastSemantics { success, error, warning, info }

/// Aviso temporal con superficie inversa y acento de variante.
///
/// La superficie es neutra inversa, oscura en claro y clara en oscuro,
/// para garantizar contraste del texto en ambos modos. La semántica la
/// carga el acento: icono de Material más barra lateral de cuatro píxeles.
///
/// El acento sale del par `onContainer` del modo contrario, porque la
/// superficie se invierte: en claro la superficie es oscura y el acento
/// debe ser claro, y en oscuro la superficie es clara y el acento debe ser
/// oscuro. Medido: el azul claro sobre la superficie oscura da 8.51 y el
/// azul oscuro sobre la clara da 8.36, ambos por encima del umbral.
///
/// Limpia avisos previos antes de mostrar el nuevo, y lleva margen
/// inferior para separarse de la barra de navegación.
class AeroToast {
  const AeroToast._();

  /// Muestra un aviso de éxito con acento verde.
  static void success(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message: message,
      semantics: _ToastSemantics.success,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Muestra un aviso de error con acento rojo.
  static void error(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message: message,
      semantics: _ToastSemantics.error,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Muestra un aviso de atención con acento ámbar.
  static void warning(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message: message,
      semantics: _ToastSemantics.warning,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Muestra un aviso informativo con acento azul.
  static void info(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message: message,
      semantics: _ToastSemantics.info,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Acento legible sobre la superficie inversa del aviso.
  static Color _accent(_ToastSemantics semantics, bool isDark) {
    if (isDark) {
      return switch (semantics) {
        _ToastSemantics.success => AppColors.successOnContainerLight,
        _ToastSemantics.error => AppColors.destructiveOnContainerLight,
        _ToastSemantics.warning => AppColors.warningOnContainerLight,
        _ToastSemantics.info => AppColors.infoOnContainerLight,
      };
    }
    return switch (semantics) {
      _ToastSemantics.success => AppColors.successOnContainerDark,
      _ToastSemantics.error => AppColors.destructiveOnContainerDark,
      _ToastSemantics.warning => AppColors.warningOnContainerDark,
      _ToastSemantics.info => AppColors.infoOnContainerDark,
    };
  }

  /// Icono de la semántica declarada.
  static IconData _icon(_ToastSemantics semantics) {
    return switch (semantics) {
      _ToastSemantics.success => Icons.check_circle_outline,
      _ToastSemantics.error => Icons.error_outline,
      _ToastSemantics.warning => Icons.warning_amber_outlined,
      _ToastSemantics.info => Icons.info_outline,
    };
  }

  static void _show(
    BuildContext context, {
    required String message,
    required _ToastSemantics semantics,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    assert(
      (actionLabel == null) == (onAction == null),
      'La etiqueta y la devolución de la acción van juntas',
    );

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final background = isDark
        ? AppColors.foregroundDark
        : AppColors.foregroundLight;
    final foreground = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final accent = _accent(semantics, isDark);
    final icon = _icon(semantics);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, color: accent, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          duration: const Duration(seconds: 3),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: accent,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
