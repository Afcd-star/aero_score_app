// lib/src/features/auth/presentation/views/sections/users_section.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_role.dart';
import 'package:aero_score_app/src/features/auth/presentation/'
    'providers/users_provider.dart';
import 'package:aero_score_app/src/features/auth/presentation/'
    'widgets/role_assignment_card.dart';
import 'package:aero_score_app/src/features/auth/presentation/widgets/'
    'user_form.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_alert_dialog.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_collapsible.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_filter_bar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_input.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_section_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Etiquetas del filtro de estado, en su orden de aparicion.
const List<String> _statusLabels = <String>[
  'Todos',
  'Pendientes',
  'Activos',
  'Inactivos',
];

/// Valores de estado por posicion del filtro. Nulo significa todos.
const List<AccountStatus?> _statusValues = <AccountStatus?>[
  null,
  AccountStatus.pendingApproval,
  AccountStatus.active,
  AccountStatus.inactive,
];

/// Roles filtrables, con todos al frente representado por nulo.
final List<UserRole?> _roleValues = <UserRole?>[
  null,
  ...UserRole.values.where((r) => r.isKnown),
];

/// Seccion de gestion de usuarios, roles y estados de cuenta.
///
/// Pantalla propia del panel, al mismo nivel que equipos y eventos, con
/// encabezado, filtros en cliente, busqueda y accion de refrescar. Los
/// filtros viven en el notificador, no en el widget, para que sobrevivan
/// a la reconstruccion y se puedan probar sin interfaz.
///
/// Alterna entre la lista y el formulario en linea, igual que la seccion
/// de competidores. El formulario monta su propio retorno y gestiona su
/// scroll interno, asi que la seccion lo devuelve directo con el mismo
/// relleno que la lista. El aviso de error lo emite el formulario y el
/// dialogo de la contraseña temporal mas el aviso de exito los emite la
/// seccion, porque solo ella conoce el ciclo de vista.
class UsersSection extends ConsumerStatefulWidget {
  /// Crea la seccion de gestion de usuarios.
  const UsersSection({super.key});

  @override
  ConsumerState<UsersSection> createState() => _UsersSectionState();
}

class _UsersSectionState extends ConsumerState<UsersSection> {
  final TextEditingController _searchCtrl = TextEditingController();

  /// Estado de pliegue de los filtros, poseido por la seccion.
  bool _filtersOpen = false;

  /// Estado de vista: lista o formulario de creacion.
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      ref.read(usersProvider.notifier).updateSearchQuery(_searchCtrl.text);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Cierra el ciclo de creacion: muestra la contraseña temporal una sola
  /// vez, vuelve a la lista y avisa el exito. El notificador ya recargo.
  Future<void> _onCreated(String temp) async {
    setState(() => _creating = false);
    await _showTempDialog(temp);
    if (!mounted) {
      return;
    }
    AeroToast.success(context, message: 'Cuenta creada y activa.');
  }

  @override
  Widget build(BuildContext context) {
    if (_creating) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: UserForm(
          onSuccess: _onCreated,
          onCancel: () => setState(() => _creating = false),
        ),
      );
    }

    final state = ref.watch(usersProvider);
    final notifier = ref.read(usersProvider.notifier);
    final visible = state.filteredUsers;
    final pendingView = state.statusFilter == AccountStatus.pendingApproval;
    final inactiveView = state.statusFilter == AccountStatus.inactive;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: AeroSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(state, visible.length),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 8),
            AeroCollapsible(
              expanded: _filtersOpen,
              onToggle: () => setState(() => _filtersOpen = !_filtersOpen),
              header: _buildFiltersHeader(state),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  AeroFilterBar(
                    label: 'Estado de la cuenta',
                    options: _statusLabels,
                    selectedIndex: _statusIndex(state.statusFilter),
                    onChanged: (i) =>
                        notifier.updateStatusFilter(_statusValues[i]),
                  ),
                  const SizedBox(height: 12),
                  AeroFilterBar(
                    label: 'Rol',
                    options: _roleValues
                        .map((r) => r?.label ?? 'Todos')
                        .toList(),
                    selectedIndex: _roleIndex(state.roleFilter),
                    onChanged: (i) => notifier.updateRoleFilter(_roleValues[i]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (pendingView) ...[
              Row(
                children: <Widget>[
                  Expanded(
                    child: AeroButton(
                      label: 'Aprobar (${visible.length})',
                      size: AeroButtonSize.sm,
                      onPressed: visible.isEmpty
                          ? null
                          : () => unawaited(
                              _runBulk(
                                context,
                                notifier,
                                visible,
                                AccountStatus.active,
                                'Aprobar',
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AeroButton(
                      label: 'Rechazar (${visible.length})',
                      size: AeroButtonSize.sm,
                      variant: AeroButtonVariant.destructive,
                      onPressed: visible.isEmpty
                          ? null
                          : () => unawaited(
                              _runBulk(
                                context,
                                notifier,
                                visible,
                                AccountStatus.inactive,
                                'Rechazar',
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (inactiveView) ...[
              SizedBox(
                width: double.infinity,
                child: AeroButton(
                  label: 'Reactivar (${visible.length})',
                  size: AeroButtonSize.sm,
                  onPressed: visible.isEmpty
                      ? null
                      : () => unawaited(
                          _runBulk(
                            context,
                            notifier,
                            visible,
                            AccountStatus.active,
                            'Reactivar',
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            state.users.when(
              loading: _buildSkeleton,
              error: (err, _) => _buildErrorState(
                err.toString(),
                () => unawaited(notifier.loadUsers()),
              ),
              data: (loaded) => _buildBody(
                loaded: loaded,
                visible: visible,
                notifier: notifier,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _statusIndex(AccountStatus? value) {
    final i = _statusValues.indexOf(value);
    return i < 0 ? 0 : i;
  }

  int _roleIndex(UserRole? value) {
    final i = _roleValues.indexOf(value);
    return i < 0 ? 0 : i;
  }

  Widget _buildHeader(UsersState state, int visibleCount) {
    final scheme = Theme.of(context).colorScheme;
    final total = state.users.value?.length ?? 0;
    final detail = state.users.isLoading
        ? 'Cargando usuarios...'
        : '$visibleCount de $total usuario(s)';

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.getGlowGradient(),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.manage_accounts,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Usuarios',
                style: AppTextStyles.baseTextTheme.titleLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AeroButton(
          label: 'Crear',
          icon: const Icon(Icons.person_add, size: 18),
          size: AeroButtonSize.sm,
          onPressed: () => setState(() => _creating = true),
        ),
        const SizedBox(width: 8),
        AeroButton(
          icon: const Icon(Icons.refresh, size: 20),
          iconOnly: true,
          size: AeroButtonSize.sm,
          variant: AeroButtonVariant.outline,
          onPressed: () => unawaited(
            ref.read(usersProvider.notifier).loadUsers(),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return AeroInput(
      controller: _searchCtrl,
      hintText: 'Buscar por nombre, email o usuario...',
      prefixIcon: const Icon(Icons.search),
    );
  }

  Widget _buildFiltersHeader(UsersState state) {
    final scheme = Theme.of(context).colorScheme;
    final active =
        (state.statusFilter != null ? 1 : 0) +
        (state.roleFilter != null ? 1 : 0);
    return Row(
      children: [
        Icon(Icons.filter_list, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          'Filtros',
          style: AppTextStyles.baseTextTheme.titleSmall?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (active > 0) ...[
          const SizedBox(width: 8),
          Text(
            '$active activo(s)',
            style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSkeleton() {
    return Column(
      children: List<Widget>.generate(
        3,
        (i) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: AeroSkeleton(height: 180),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, VoidCallback onRetry) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.error),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: scheme.error, size: 32),
          const SizedBox(height: 8),
          Text(
            'Error: $error',
            textAlign: TextAlign.center,
            style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
          const SizedBox(height: 12),
          AeroButton(
            label: 'Reintentar',
            icon: const Icon(Icons.refresh, size: 18),
            variant: AeroButtonVariant.outline,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required List<UserEntity> loaded,
    required List<UserEntity> visible,
    required UsersNotifier notifier,
  }) {
    if (loaded.isEmpty) {
      return AeroEmptyState(
        icon: Icons.person_off_outlined,
        title: _searchCtrl.text.isNotEmpty
            ? 'No se encontraron resultados'
            : 'No hay usuarios registrados',
        message: _searchCtrl.text.isNotEmpty
            ? 'Prueba con otro nombre, email o usuario.'
            : 'Los usuarios aparecen aqui al registrarse en la app.',
      );
    }
    if (visible.isEmpty) {
      return const AeroEmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'Ningun usuario coincide con los filtros',
        message: 'Cambia el estado o el rol para ver mas usuarios.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final user = visible[index];
        return RoleAssignmentCard(
          user: user,
          currentRole: user.role,
          availableRoles: UserRole.values
              .where((role) => role.isKnown)
              .toList(),
          onRoleChanged: notifier.updateUserRole,
          onStatusChanged: notifier.updateUserStatus,
        );
      },
    );
  }

  Future<void> _runBulk(
    BuildContext context,
    UsersNotifier notifier,
    List<UserEntity> targets,
    AccountStatus target,
    String verb,
  ) async {
    final destructive = target == AccountStatus.inactive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AeroAlertDialog(
        title: '$verb ${targets.length} cuenta(s)',
        content: destructive
            ? 'Las cuentas quedan inactivas y no podrán entrar a la app. '
                  'No se borra ningún registro y puedes reactivarlas.'
            : 'Las cuentas quedan activas y podrán entrar a la app.',
        icon: destructive
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline,
        actions: <Widget>[
          AeroButton(
            label: 'Cancelar',
            variant: AeroButtonVariant.ghost,
            size: AeroButtonSize.sm,
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          AeroButton(
            label: verb,
            size: AeroButtonSize.sm,
            variant: destructive
                ? AeroButtonVariant.destructive
                : AeroButtonVariant.primary,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final outcome = await notifier.updateUsersStatus(
      targets,
      target,
    );
    if (!context.mounted) {
      return;
    }
    AeroToast.info(
      context,
      message:
          '${outcome.updated} actualizada(s), ${outcome.failed} '
          'fallida(s), ${outcome.skipped} omitida(s).',
    );
  }

  /// Muestra el dialogo de la contraseña temporal.
  ///
  /// No se cierra tocando fuera porque perder la contraseña deja una
  /// cuenta activa cuya clave nadie conoce. El administrador debe
  /// copiarla o confirmar que la guardo antes de cerrar.
  Future<void> _showTempDialog(String temp) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AeroAlertDialog(
        title: 'Cuenta creada',
        content:
            'Contraseña temporal: $temp\n\nComparta esta contraseña '
            'con la persona. No volverá a mostrarse en la aplicación.',
        icon: Icons.key_rounded,
        actions: <Widget>[
          AeroButton(
            label: 'Copiar',
            variant: AeroButtonVariant.ghost,
            size: AeroButtonSize.sm,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: temp));
              if (!dialogContext.mounted) {
                return;
              }
              AeroToast.info(dialogContext, message: 'Contraseña copiada.');
            },
          ),
          AeroButton(
            label: 'Ya la guardé',
            size: AeroButtonSize.sm,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    );
  }
}
