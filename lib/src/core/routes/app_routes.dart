// lib/src/core/routes/app_routes.dart
import 'dart:async';
import 'package:aero_score_app/src/'
    'features/admin/presentation/views/admin_dashboard_view.dart';
import 'package:aero_score_app/src/'
    'features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/'
    'features/auth/domain/entities/user_entity.dart';
import 'package:aero_score_app/src/'
    'features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/'
    'features/auth/presentation/providers/auth_notifier.dart';
import 'package:aero_score_app/src/'
    'features/auth/presentation/views/auth_view.dart';
import 'package:aero_score_app/src/'
    'features/auth/presentation/views/change_password_view.dart';
import 'package:aero_score_app/src/'
    'features/auth/presentation/views/pending_approval_view.dart';
import 'package:aero_score_app/src/'
    'features/auth/presentation/views/unknown_role_view.dart';
import 'package:aero_score_app/src/'
    'features/scoring/presentation/'
    'views/judge_principal_placeholder_view.dart';
import 'package:aero_score_app/src/shared/presentation/views/splash_view.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_module_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Marca si la pantalla de arranque ya se sirvio en esta ejecucion.
///
/// El enrutador se recrea en cada cambio de autenticacion, y sin esta
/// marca toda recreacion volveria a la ubicacion inicial y repetiria el
/// arranque tras cada acceso o cierre de sesion. La marca es de modulo y
/// no de instancia, asi que sobrevive a las recreaciones.
bool _splashShown = false;

/// Proveedor global del enrutador de la aplicación.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: _splashShown ? '/login' : '/splash',
    debugLogDiagnostics: true,
    redirect: (_, state) {
      final location = state.matchedLocation;

      // La pantalla de arranque se goberna sola con su
      // temporizador, asi que el redireccionamiento no la
      // interrumpe en ningun estado.
      if (location == '/splash') {
        _splashShown = true;
        return null;
      }

      return switch (authState) {
        AuthInitial() ||
        AuthLoading() ||
        AuthError() => location == '/login' ? null : '/login',
        AuthPendingApproval() =>
          location == '/pending-approval' ? null : '/pending-approval',
        AuthSuccess(:final user) => _successRedirect(
          location: location,
          user: user,
        ),
      };
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashView(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const AuthView(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (_, _) => const ChangePasswordView(),
      ),
      GoRoute(
        path: '/pending-approval',
        builder: (_, _) => const PendingApprovalView(),
      ),
      GoRoute(
        path: '/unknownrole',
        builder: (_, _) => const UnknownRoleView(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, _) => const AdminDashboardView(),
        routes: [
          GoRoute(
            path: 'home',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'teams',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'events',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'competitors',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'users',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, _) => const AdminDashboardView(),
          ),
          GoRoute(
            path: 'rules',
            builder: (_, _) => const AdminDashboardView(),
          ),
        ],
      ),
      GoRoute(
        path: '/judge/difficulty',
        builder: (_, _) => const JudgePrincipalPlaceholderView(
          role: UserRole.judgeD,
        ),
      ),
      GoRoute(
        path: '/judge/execution',
        builder: (_, _) => const JudgePrincipalPlaceholderView(
          role: UserRole.judgeE,
        ),
      ),
      GoRoute(
        path: '/judge/artistry',
        builder: (_, _) => const JudgePrincipalPlaceholderView(
          role: UserRole.judgeA,
        ),
      ),
      GoRoute(
        path: '/judge/principal',
        builder: (_, _) => const JudgePrincipalPlaceholderView(
          role: UserRole.judgeP,
        ),
      ),
      GoRoute(
        path: '/coach',
        builder: (_, _) => AeroModulePlaceholder(
          title: UserRole.coach.label,
          description:
              'Este módulo está en desarrollo. '
              'Aún no permite gestionar tus equipos desde aquí.',
          actionLabel: 'Cerrar sesión',
          actionIcon: Icons.logout_rounded,
          onAction: () => unawaited(ref.read(authProvider.notifier).logout()),
        ),
      ),
      GoRoute(
        path: '/organizer',
        builder: (_, _) => AeroModulePlaceholder(
          title: UserRole.organizer.label,
          description:
              'Este módulo está en desarrollo. '
              'Aún no permite organizar eventos desde aquí.',
          actionLabel: 'Cerrar sesión',
          actionIcon: Icons.logout_rounded,
          onAction: () => unawaited(ref.read(authProvider.notifier).logout()),
        ),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text('Ruta no encontrada: ${state.uri.path}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Ir al login'),
              ),
            ],
          ),
        ),
      );
    },
  );
});

String? _successRedirect({
  required String location,
  required UserEntity user,
}) {
  final isAdminRoute = location.startsWith('/admin');
  final isLoginRoute = location == '/login';
  final isChangePasswordRoute = location == '/change-password';
  final isPendingRoute = location == '/pending-approval';
  final isUnknownRoleRoute = location == '/unknownrole';
  final isJudgeRoute = location.startsWith('/judge');
  final isCoachRoute = location == '/coach';
  final isOrganizerRoute = location == '/organizer';

  if (user.role == UserRole.unknown) {
    return isUnknownRoleRoute ? null : '/unknownrole';
  }

  if (user.status != AccountStatus.active) {
    return isPendingRoute ? null : '/pending-approval';
  }

  // La credencial temporal conocida por el administrador sigue viva
  // hasta que el dueño la rota. La puerta precede al destino por rol.
  if (user.passwordChangeRequired) {
    return isChangePasswordRoute ? null : '/change-password';
  }

  if (isAdminRoute) {
    if (user.role == UserRole.admin) {
      return null;
    }
    return _routeForRole(user.role);
  }

  if (isJudgeRoute) {
    if (user.role == UserRole.admin || user.role.isJudge) {
      return null;
    }
    return _routeForRole(user.role);
  }

  if (isCoachRoute) {
    if (user.role == UserRole.admin || user.role == UserRole.coach) {
      return null;
    }
    return _routeForRole(user.role);
  }

  if (isOrganizerRoute) {
    if (user.role == UserRole.admin || user.role == UserRole.organizer) {
      return null;
    }
    return _routeForRole(user.role);
  }

  if (isLoginRoute ||
      isPendingRoute ||
      isUnknownRoleRoute ||
      isChangePasswordRoute) {
    final target = _routeForRole(user.role);
    return target == location ? null : target;
  }

  return null;
}

String _routeForRole(UserRole role) {
  return switch (role) {
    UserRole.admin => '/admin/home',
    UserRole.judgeA => '/judge/artistry',
    UserRole.judgeD => '/judge/difficulty',
    UserRole.judgeE => '/judge/execution',
    UserRole.judgeP => '/judge/principal',
    UserRole.organizer => '/organizer',
    UserRole.coach => '/coach',
    UserRole.viewer => '/pending-approval',
    UserRole.unknown => '/unknownrole',
  };
}
