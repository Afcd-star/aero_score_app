// lib/src/features/auth/presentation/views/change_password_view.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_input.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Pantalla de rotación obligatoria de la contraseña temporal.
///
/// Es hermana de la de cuenta pendiente, no de los formularios de lista:
/// no hay retorno porque el cambio es obligatorio, así que no usa el
/// andamiaje con retorno anclado, que dejaría un encabezado vacío. La
/// única salida sin cambiar la clave es cerrar sesión.
///
/// La política de la clave nueva espeja el esquema vivo: mínimo ocho
/// caracteres, confirmación coincidente y distinta de la actual.
class ChangePasswordView extends ConsumerStatefulWidget {
  /// Crea la pantalla de cambio obligatorio.
  const ChangePasswordView({super.key});

  @override
  ConsumerState<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends ConsumerState<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _oldHidden = true;
  bool _newHidden = true;
  bool _confirmHidden = true;
  bool _busy = false;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final outcome = await ref
        .read(authProvider.notifier)
        .changePassword(
          oldPassword: _oldCtrl.text,
          newPassword: _newCtrl.text,
          passwordConfirm: _confirmCtrl.text,
        );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    final error = outcome.error;
    if (error != null) {
      AeroToast.error(context, message: error);
      return;
    }
    AeroToast.success(
      context,
      message: 'Contraseña actualizada. Entrando al módulo.',
    );
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) {
      return;
    }
    context.go('/login');
  }

  Widget _eye({required bool hidden, required VoidCallback onToggle}) {
    return AeroButton(
      iconOnly: true,
      variant: AeroButtonVariant.ghost,
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 20,
      ),
      onPressed: onToggle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.lock_reset, size: 64, color: scheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Cambia tu contraseña',
                  style: AppTextStyles.baseTextTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tu cuenta fue creada por un administrador con una '
                  'contraseña temporal. Define una propia para continuar.',
                  style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: AeroCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AeroInput(
                          controller: _oldCtrl,
                          labelText: 'Contraseña actual',
                          obscureText: _oldHidden,
                          enabled: !_busy,
                          suffixIcon: _eye(
                            hidden: _oldHidden,
                            onToggle: () =>
                                setState(() => _oldHidden = !_oldHidden),
                          ),
                          validator: (value) => (value == null || value.isEmpty)
                              ? 'Escribe tu contraseña actual.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        AeroInput(
                          controller: _newCtrl,
                          labelText: 'Contraseña nueva',
                          obscureText: _newHidden,
                          enabled: !_busy,
                          suffixIcon: _eye(
                            hidden: _newHidden,
                            onToggle: () =>
                                setState(() => _newHidden = !_newHidden),
                          ),
                          validator: (value) {
                            final text = value ?? '';
                            if (text.length < 8) {
                              return 'Debe tener al menos ocho caracteres.';
                            }
                            if (text == _oldCtrl.text) {
                              return 'Debe ser distinta de la actual.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        AeroInput(
                          controller: _confirmCtrl,
                          labelText: 'Repite la contraseña nueva',
                          obscureText: _confirmHidden,
                          enabled: !_busy,
                          suffixIcon: _eye(
                            hidden: _confirmHidden,
                            onToggle: () => setState(
                              () => _confirmHidden = !_confirmHidden,
                            ),
                          ),
                          validator: (value) => value != _newCtrl.text
                              ? 'Las contraseñas no coinciden.'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AeroButton(
                  label: _busy ? 'Cambiando...' : 'Cambiar contraseña',
                  fullWidth: true,
                  onPressed: _busy ? null : () => unawaited(_submit()),
                ),
                const SizedBox(height: 12),
                AeroButton(
                  label: 'Cerrar sesión',
                  variant: AeroButtonVariant.ghost,
                  fullWidth: true,
                  onPressed: _busy ? null : () => unawaited(_logout()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
