// lib/src/features/auth/presentation/widgets/role_assignment_card.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_role.dart';
import 'package:aero_score_app/src/features/auth/presentation/widgets/'
    'role_badge.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_alert_dialog.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_avatar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_badge.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_sheet.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';

/// Tarjeta de un usuario con su rol actual y la accion de cambiarlo.
///
/// Las superficies y los textos salen del esquema de tema, no de
/// constantes cableadas, para que sea legible en claro y en oscuro.
///
/// El selector de rol es una hoja del catalogo con el mismo patron de
/// tesela que los otros selectores, radio de seleccion, identidad por
/// `RoleBadge` medido y confirmacion que devuelve el rol elegido. Los
/// avisos de resultado salen por `AeroToast`, no por el mensajero crudo.
class RoleAssignmentCard extends StatelessWidget {
  /// Crea la tarjeta con el usuario, su rol y el catalogo disponible.
  const RoleAssignmentCard({
    required this.user,
    required this.currentRole,
    required this.availableRoles,
    required this.onRoleChanged,
    required this.onStatusChanged,
    super.key,
  });

  /// Usuario al que pertenece la tarjeta.
  final UserEntity user;

  /// Rol que el usuario tiene actualmente.
  final UserRole currentRole;

  /// Roles que se pueden asignar, ya filtrados por el consumidor.
  final List<UserRole> availableRoles;

  /// Accion solicitada al confirmar un rol distinto del actual.
  ///
  /// Devuelve el resultado de la escritura para que la tarjeta avise del
  /// fallo en lugar de descartarlo en silencio.
  final Future<bool> Function(String userId, UserRole newRole) onRoleChanged;

  /// Accion solicitada al aprobar o mover el estado de la cuenta.
  final Future<bool> Function(String userId, AccountStatus newStatus)
  onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final primary = _primaryAction;
    final secondary = _secondaryAction;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AeroAvatar(fallbackText: user.fullName, radius: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      '@${user.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rol actual:',
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RoleBadge(role: currentRole),
                  ],
                ),
              ),
              AeroButton(
                label: 'Cambiar Rol',
                icon: const Icon(Icons.edit_outlined, size: 16),
                variant: AeroButtonVariant.brandSoft,
                size: AeroButtonSize.sm,
                onPressed: () => unawaited(_pickRole(context)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estado de la cuenta:',
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AeroBadge(
                      label: _statusLabel,
                      variant: _statusVariant,
                      size: BadgeSize.small,
                    ),
                  ],
                ),
              ),
              if (primary != null)
                SizedBox(
                  width: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AeroButton(
                        label: primary.label,
                        size: AeroButtonSize.sm,
                        fullWidth: true,
                        variant: primary.destructive
                            ? AeroButtonVariant.destructive
                            : AeroButtonVariant.primary,
                        icon: Icon(
                          primary.destructive
                              ? Icons.block
                              : Icons.check_circle_outline,
                          size: 16,
                        ),
                        onPressed: () =>
                            unawaited(_runStatusAction(context, primary)),
                      ),
                      if (secondary != null) ...[
                        const SizedBox(height: 6),
                        AeroButton(
                          label: secondary.label,
                          size: AeroButtonSize.sm,
                          fullWidth: true,
                          variant: AeroButtonVariant.destructive,
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => unawaited(
                            _runStatusAction(context, secondary),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String get _statusLabel {
    if (user.isApproved) {
      return 'Activo';
    }
    if (user.isPending) {
      return 'Pendiente';
    }
    if (user.isInactive) {
      return 'Inactivo';
    }
    return 'Estado no reconocido';
  }

  BadgeVariant get _statusVariant {
    if (user.isApproved) {
      return BadgeVariant.success;
    }
    if (user.isPending) {
      return BadgeVariant.warning;
    }
    if (user.isInactive) {
      return BadgeVariant.secondary;
    }
    return BadgeVariant.destructive;
  }

  ({String label, AccountStatus target, bool destructive})? get _primaryAction {
    if (user.isPending) {
      return (
        label: 'Aprobar',
        target: AccountStatus.active,
        destructive: false,
      );
    }
    if (user.isApproved) {
      return (
        label: 'Desactivar',
        target: AccountStatus.inactive,
        destructive: true,
      );
    }
    if (user.isInactive) {
      return (
        label: 'Reactivar',
        target: AccountStatus.active,
        destructive: false,
      );
    }
    return null;
  }

  ({String label, AccountStatus target, bool destructive})?
  get _secondaryAction {
    if (user.isPending) {
      return (
        label: 'Rechazar',
        target: AccountStatus.inactive,
        destructive: true,
      );
    }
    return null;
  }

  Future<void> _runStatusAction(
    BuildContext context,
    ({String label, AccountStatus target, bool destructive}) action,
  ) async {
    if (action.destructive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AeroAlertDialog(
          title: '${action.label} cuenta',
          content: action.label == 'Rechazar'
              ? 'La solicitud se rechaza y la cuenta queda inactiva. '
                    'No se borra el registro y puedes reactivarla.'
              : 'La persona no podrá entrar a la app hasta que su cuenta '
                    'se reactive. Puedes reactivarla desde esta tarjeta.',
          icon: Icons.warning_amber_rounded,
          actions: <Widget>[
            AeroButton(
              label: 'Cancelar',
              variant: AeroButtonVariant.ghost,
              size: AeroButtonSize.sm,
              onPressed: () => Navigator.pop(dialogContext, false),
            ),
            AeroButton(
              label: 'Desactivar',
              variant: AeroButtonVariant.destructive,
              size: AeroButtonSize.sm,
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        return;
      }
    }
    if (!context.mounted) {
      return;
    }
    final ok = await onStatusChanged(user.id, action.target);
    if (!context.mounted) {
      return;
    }
    if (ok) {
      AeroToast.success(context, message: 'Cuenta actualizada.');
    } else {
      AeroToast.error(context, message: 'No se pudo actualizar la cuenta.');
    }
  }

  /// Abre la hoja de seleccion de rol y aplica el rol devuelto.
  ///
  /// Si la hoja se cierra sin elegir, o se elige el rol actual, no se
  /// escribe nada y no se avisa nada, porque no hubo cambio.
  Future<void> _pickRole(BuildContext context) async {
    final selected = await showModalBottomSheet<UserRole>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RolePickerSheet(
        userName: user.fullName,
        availableRoles: availableRoles,
        initialRole: currentRole,
      ),
    );
    if (selected == null || selected == currentRole || !context.mounted) {
      return;
    }
    final ok = await onRoleChanged(user.id, selected);
    if (!context.mounted) {
      return;
    }
    if (ok) {
      AeroToast.success(context, message: 'Rol actualizado.');
    } else {
      AeroToast.error(context, message: 'No se pudo actualizar el rol.');
    }
  }
}

/// Hoja de seleccion de rol con estado temporal.
///
/// Mismo patron de tesela que los otros selectores del catalogo: radio de
/// seleccion, tinte de marca al elegir, y la identidad del rol pintada por
/// `RoleBadge`, que es el par medido, en vez de un contenedor con alfa
/// cableado sobre el color del rol.
class _RolePickerSheet extends StatefulWidget {
  const _RolePickerSheet({
    required this.userName,
    required this.availableRoles,
    required this.initialRole,
  });

  final String userName;
  final List<UserRole> availableRoles;
  final UserRole initialRole;

  @override
  State<_RolePickerSheet> createState() => _RolePickerSheetState();
}

class _RolePickerSheetState extends State<_RolePickerSheet> {
  late UserRole _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialRole;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AeroSheet(
      title: 'Asignar Rol',
      subtitle: widget.userName,
      headerGradient: true,
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      onClose: () => Navigator.pop(context),
      actions: [
        Expanded(
          child: AeroButton(
            label: 'Asignar',
            fullWidth: true,
            onPressed: () => Navigator.pop(context, _selected),
          ),
        ),
      ],
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: widget.availableRoles.length,
        itemBuilder: (ctx, i) {
          final role = widget.availableRoles[i];
          final isSelected = role == _selected;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.fuchsia.withValues(alpha: 0.08)
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.fuchsia.withValues(alpha: 0.5)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _selected = role),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.fuchsia
                                : scheme.outline,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppColors.fuchsia
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              role.label,
                              style: AppTextStyles.baseTextTheme.bodyLarge
                                  ?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              role.description,
                              style: AppTextStyles.baseTextTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      RoleBadge(role: role),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
