// lib/src/features/auth/presentation/views/pending_approval_view.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/'
    'presentation/providers/auth_notifier.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vista que informa al usuario que su cuenta está pendiente de aprobación.
///
/// Sigue el tema como el resto de la aplicación: fondo, textos y tarjeta
/// salen del esquema, y los dos paneles usan los pares semánticos de
/// contenedor por modo, opacos y medidos. La identidad la cargan el reloj
/// ámbar y los paneles, no un fondo cableado.
///
/// El cierre de sesión no se pinta de rojo porque es una acción reversible,
/// y el verificar estado es discreto. Los avisos del verificar salen por
/// `AeroToast` con semántica por resultado y solo se emiten si el contexto
/// sigue montado tras la espera.
class PendingApprovalView extends ConsumerWidget {
  /// Crea la vista de cuenta pendiente.
  const PendingApprovalView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final user = switch (authState) {
      AuthSuccess(:final user) => user,
      _ => null,
    };

    final warningBg = isDark
        ? AppColors.warningContainerDark
        : AppColors.warningContainerLight;
    final warningFg = isDark
        ? AppColors.warningOnContainerDark
        : AppColors.warningOnContainerLight;
    final infoBg = isDark
        ? AppColors.infoContainerDark
        : AppColors.infoContainerLight;
    final infoFg = isDark
        ? AppColors.infoOnContainerDark
        : AppColors.infoOnContainerLight;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: warningBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: warningFg, width: 3),
                  ),
                  child: Icon(
                    Icons.hourglass_empty,
                    size: 64,
                    color: warningFg,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Cuenta Pendiente de Aprobación',
                  style: AppTextStyles.baseTextTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Tu cuenta ha sido creada exitosamente, '
                  'pero aún está esperando la aprobación '
                  'de un administrador.',
                  style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (user != null) ...[
                  AeroCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Información de la cuenta:',
                          style: AppTextStyles.baseTextTheme.labelLarge
                              ?.copyWith(color: scheme.onSurface),
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow('Usuario', user.username, scheme),
                        _buildInfoRow('Email', user.email, scheme),
                        _buildInfoRow('Estado', user.status.label, scheme),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: infoBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: infoFg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: infoFg, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '¿Qué debes hacer?',
                            style: AppTextStyles.baseTextTheme.labelLarge
                                ?.copyWith(color: infoFg),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '• Un administrador revisará tu solicitud\n'
                        '• Recibirás una notificación cuando sea aprobada\n'
                        '• Esto puede tomar de 24 a 48 horas',
                        style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                          color: infoFg,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                AeroButton(
                  label: 'Cerrar Sesión',
                  icon: const Icon(Icons.logout),
                  onPressed: () => unawaited(
                    ref.read(authProvider.notifier).logout(),
                  ),
                  variant: AeroButtonVariant.secondary,
                  fullWidth: true,
                ),
                const SizedBox(height: 12),
                AeroButton(
                  label: 'Verificar Estado',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => unawaited(_refreshStatus(context, ref)),
                  variant: AeroButtonVariant.ghost,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'Protegido',
              style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _refreshStatus(BuildContext context, WidgetRef ref) async {
  final outcome = await ref.read(authProvider.notifier).refreshAccountStatus();
  // Guarda obligatoria: el contexto puede desmontarse durante la espera y
  // emitir un aviso con un contexto muerto es el defecto que el analizador
  // señala como uso de contexto a través de un hueco asíncrono.
  if (!context.mounted) {
    return;
  }
  final error = outcome.error;
  if (error != null) {
    AeroToast.error(context, message: error);
  } else if (outcome.approved) {
    AeroToast.success(
      context,
      message: 'Cuenta aprobada. Entrando al módulo.',
    );
  } else {
    AeroToast.info(
      context,
      message: 'Tu cuenta sigue pendiente de aprobación.',
    );
  }
}
