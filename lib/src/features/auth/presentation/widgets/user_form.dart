// lib/src/features/auth/presentation/widgets/user_form.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/domain/user_creation_rules.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_form.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_form_scaffold.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_input.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_select.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Formulario en línea para crear un usuario desde el panel de administración.
///
/// Sigue el patrón de `CompetitorForm` y `TeamForm`: pieza propia envuelta
/// en [AeroFormScaffold] con devolución al cancelar y aviso al tener éxito.
/// El formulario no sabe de diálogos de contraseña temporal ni de avisos
/// de éxito; esos los abre la sección tras `onSuccess`. Eso mantiene la
/// pieza pura: solo valida y escribe.
///
/// La contraseña se autogenera en el momento del submit con azar
/// criptográfico del dominio, así que el administrador nunca la escribe
/// ni la ve antes de confirmar.
class UserForm extends ConsumerStatefulWidget {
  /// Crea el formulario con sus devoluciones de éxito y cancelación.
  const UserForm({
    required this.onSuccess,
    super.key,
    this.onCancel,
  });

  /// Devolución al crearse la cuenta con éxito. Lleva la contraseña
  /// temporal para que la sección la muestre una sola vez.
  final void Function(String tempPassword) onSuccess;

  /// Devolución al cancelar sin crear.
  final VoidCallback? onCancel;

  @override
  ConsumerState<UserForm> createState() => _UserFormState();
}

class _UserFormState extends ConsumerState<UserForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();

  UserRole? _role;
  String? _roleError;

  bool _busy = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  /// Vacia el formulario sin salir de el, igual que competitor_form.
  void _clearForm() {
    _formKey.currentState?.reset();
    _userCtrl.clear();
    _emailCtrl.clear();
    _nameCtrl.clear();
    setState(() {
      _role = null;
      _roleError = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_role == null) {
      setState(() => _roleError = 'Elija un rol.');
      return;
    }
    final names = splitFullName(_nameCtrl.text);
    final temp = generateTempPassword();
    setState(() => _busy = true);
    final outcome = await ref
        .read(usersProvider.notifier)
        .createUser(
          username: _userCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          firstName: names.firstName,
          lastName: names.lastName,
          role: _role!,
          tempPassword: temp,
        );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    final error = outcome.error;
    if (error != null) {
      // El error lo emite el formulario, igual que en competitor_form,
      // y el exito lo emite la seccion junto al dialogo de la temporal.
      AeroToast.error(context, message: error);
      return;
    }
    widget.onSuccess(temp);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark
        ? AppColors.mutedForegroundDark
        : AppColors.mutedForegroundLight;

    return AeroFormScaffold(
      onBack: widget.onCancel,
      body: AeroForm(
        formKey: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nuevo usuario',
              style: AppTextStyles.baseTextTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Complete los datos. La contraseña se generará automáticamente '
              'y se mostrará una sola vez al confirmar.',
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: subtitleColor,
              ),
            ),
            const SizedBox(height: 24),
            AeroFormField(
              label: 'Usuario',
              required: true,
              field: AeroInput(
                controller: _userCtrl,
                hintText: 'Hasta quince caracteres',
                maxLength: 15,
                enabled: !_busy,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Escriba el usuario.'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            AeroFormField(
              label: 'Correo',
              required: true,
              field: AeroInput(
                controller: _emailCtrl,
                hintText: 'persona@dominio',
                keyboardType: TextInputType.emailAddress,
                enabled: !_busy,
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty) {
                    return 'Escriba el correo.';
                  }
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
                      ? null
                      : 'El correo no tiene formato válido.';
                },
              ),
            ),
            const SizedBox(height: 16),
            AeroFormField(
              label: 'Nombre y apellidos',
              required: true,
              field: AeroInput(
                controller: _nameCtrl,
                hintText: 'Escriba nombre y apellidos',
                enabled: !_busy,
                validator: (v) {
                  final tokens = (v ?? '')
                      .trim()
                      .split(RegExp(r'\s+'))
                      .where((t) => t.isNotEmpty)
                      .toList();
                  if (tokens.isEmpty) {
                    return 'Escriba el nombre.';
                  }
                  return tokens.length < 2
                      ? 'Escriba nombre y al menos un apellido.'
                      : null;
                },
              ),
            ),
            const SizedBox(height: 16),
            AeroFormField(
              label: 'Rol',
              required: true,
              errorText: _roleError,
              field: AeroSelect<UserRole>(
                hint: 'Elija el rol de la cuenta',
                items: UserRole.values
                    .where((r) => r.isKnown)
                    .map((r) => AeroSelectItem(value: r, label: r.label))
                    .toList(),
                value: _role,
                onChanged: (r) => setState(() {
                  _role = r;
                  _roleError = null;
                }),
              ),
            ),
            const SizedBox(height: 24),
            AeroButton(
              label: _busy ? 'Creando...' : 'Crear usuario',
              fullWidth: true,
              onPressed: _busy ? null : () => unawaited(_submit()),
              gradient: AppColors.getGlowGradient(),
            ),
            const SizedBox(height: 12),
            AeroButton(
              label: 'Limpiar',
              fullWidth: true,
              variant: AeroButtonVariant.outline,
              onPressed: _busy ? null : _clearForm,
            ),
          ],
        ),
      ),
    );
  }
}
