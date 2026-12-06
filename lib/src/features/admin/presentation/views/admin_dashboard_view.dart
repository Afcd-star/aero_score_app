// lib/src/features/admin/presentation/views/admin_dashboard_view.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/admin/domain/admin_section_catalog.dart';
import 'package:aero_score_app/src/features/admin/presentation/'
    'admin_section_ui.dart';
import 'package:aero_score_app/src/features/admin/presentation/views/'
    'sections/home_section.dart';
import 'package:aero_score_app/src/features/admin/presentation/views/'
    'sections/rules_section.dart';
import 'package:aero_score_app/src/features/admin/presentation/views/'
    'sections/settings_section.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/presentation/providers/'
    'auth_notifier.dart';
import 'package:aero_score_app/src/features/auth/presentation/views/sections/users_section.dart';
import 'package:aero_score_app/src/features/competitors/presentation/views/'
    'competitors_section.dart';
import 'package:aero_score_app/src/features/events/presentation/views/'
    'events_section.dart';
import 'package:aero_score_app/src/features/teams/presentation/views/'
    'teams_section.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/aero_avatar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_background.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Secciones del menu lateral, en su orden de aparicion.
const List<AdminSectionCatalog> _menuSections = <AdminSectionCatalog>[
  AdminSectionCatalog.home,
  AdminSectionCatalog.events,
  AdminSectionCatalog.teams,
  AdminSectionCatalog.competitors,
  AdminSectionCatalog.rules,
  AdminSectionCatalog.users,
  AdminSectionCatalog.settings,
];

/// Secciones de la barra inferior, en su orden de aparicion.
const List<AdminSectionCatalog> _bottomSections = <AdminSectionCatalog>[
  AdminSectionCatalog.home,
  AdminSectionCatalog.events,
  AdminSectionCatalog.teams,
  AdminSectionCatalog.rules,
];

/// Vista principal del panel de administracion.
///
/// La seccion activa se deriva de la ruta en cada construccion, asi que
/// el enrutador es la unica fuente de verdad. El unico estado local es
/// la apertura del menu lateral, que es efimero y no navega.
class AdminDashboardView extends ConsumerStatefulWidget {
  /// Crea la vista del panel de administracion.
  const AdminDashboardView({super.key});

  @override
  ConsumerState<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends ConsumerState<AdminDashboardView> {
  bool _showMenu = false;

  /// Deduce la seccion activa desde la ruta actual.
  AdminSectionCatalog _sectionFromRoute(String location) {
    final parts = location.split('/');
    if (parts.length > 2 && parts[1] == 'admin') {
      for (final section in AdminSectionCatalog.values) {
        if (section.pathName == parts[2]) {
          return section;
        }
      }
    }
    return AdminSectionCatalog.home;
  }

  /// Navega a la seccion indicada y cierra el menu si se solicita.
  void _navigateTo(AdminSectionCatalog section, {bool closeMenu = false}) {
    if (closeMenu) {
      setState(() => _showMenu = false);
    }
    context.go('/admin/${section.pathName}');
  }

  /// Cierra la sesion y navega al login solo cuando el cierre termina.
  Future<void> _signOut() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) {
      return;
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = switch (authState) {
      AuthSuccess(:final user) => user,
      _ => null,
    };
    final activeSection = _sectionFromRoute(
      GoRouterState.of(context).uri.path,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: Stack(
        children: [
          AeroBackground(
            reducedGlow: true,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(child: _buildContent(activeSection)),
                  _buildBottomNavigation(activeSection),
                ],
              ),
            ),
          ),
          if (_showMenu) _buildSideMenu(user, activeSection),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.getGlowGradient(),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AeroButton(
            iconOnly: true,
            variant: AeroButtonVariant.ghost,
            icon: const Icon(
              Icons.menu_rounded,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () => setState(() => _showMenu = true),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'AeroScore',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.baseTextTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Panel de Administración',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          AeroButton(
            iconOnly: true,
            variant: AeroButtonVariant.ghost,
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () => unawaited(_signOut()),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AdminSectionCatalog section) {
    return switch (section) {
      AdminSectionCatalog.home => const HomeSection(),
      AdminSectionCatalog.teams => const TeamsSection(),
      AdminSectionCatalog.events => const EventsSection(),
      AdminSectionCatalog.competitors => const CompetitorsSection(),
      AdminSectionCatalog.users => const UsersSection(),
      AdminSectionCatalog.rules => const RulesSection(),
      AdminSectionCatalog.settings => const SettingsSection(),
    };
  }

  Widget _buildBottomNavigation(AdminSectionCatalog activeSection) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _bottomSections.map((section) {
          return _buildBottomNavItem(
            section: section,
            isActive: activeSection == section,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required AdminSectionCatalog section,
    required bool isActive,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final color = isActive ? AppColors.fuchsia : scheme.onSurfaceVariant;
    return GestureDetector(
      onTap: () => _navigateTo(section),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(section.iconRounded, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            section.label,
            style: AppTextStyles.baseTextTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenu(UserEntity? user, AdminSectionCatalog activeSection) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showMenu = false),
          child: Container(
            color: scheme.scrim.withValues(alpha: 0.5),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Material(
            color: scheme.surface,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 280,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Monograma de la aplicacion sobre la pieza de
                        // avatar, con dos letras y radio de veinticuatro.
                        AeroAvatar(
                          fallbackText: user!.fullName,
                          radius: 25,
                          maxInitials: 2,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.baseTextTheme.titleSmall
                                    ?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              Text(
                                user.role.label,
                                style: AppTextStyles.baseTextTheme.bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: scheme.outlineVariant),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: _menuSections.map((section) {
                        return _buildMenuItem(
                          section: section,
                          isActive: activeSection == section,
                        );
                      }).toList(),
                    ),
                  ),
                  Divider(height: 1, color: scheme.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: AeroButton(
                      label: 'Cerrar sesión',
                      icon: const Icon(Icons.logout, size: 18),
                      variant: AeroButtonVariant.destructive,
                      size: AeroButtonSize.sm,
                      fullWidth: true,
                      onPressed: () => unawaited(_signOut()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required AdminSectionCatalog section,
    required bool isActive,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => _navigateTo(section, closeMenu: true),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: isActive ? AppColors.getGlowGradient() : null,
          borderRadius: BorderRadius.circular(8),
          color: isActive ? null : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              section.iconOutlined,
              // Primitiva legitima sobre degradado cuando esta activo.
              // Inactivo usa el texto variante del esquema, igual que la
              // barra inferior, por decision del autor.
              color: isActive ? Colors.white : scheme.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              section.label,
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
