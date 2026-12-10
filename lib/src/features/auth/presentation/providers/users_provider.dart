// lib/src/features/auth/presentation/providers/users_provider.dart
import 'dart:async';

import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/domain/repositories/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Estado de la gestion de usuarios, roles y estados de cuenta.
class UsersState {
  /// Crea el estado con sus datos, su busqueda y sus filtros.
  const UsersState({
    this.users = const AsyncValue.loading(),
    this.searchQuery = '',
    this.isUpdating = false,
    this.statusFilter,
    this.roleFilter,
  });

  /// Usuarios cargados o error de carga.
  final AsyncValue<List<UserEntity>> users;

  /// Texto actual del buscador.
  final String searchQuery;

  /// Indica si hay una actualizacion en curso.
  final bool isUpdating;

  /// Estado de cuenta por el que filtrar. Nulo significa todos.
  final AccountStatus? statusFilter;

  /// Rol por el que filtrar. Nulo significa todos.
  final UserRole? roleFilter;

  /// Copia el estado sobrescribiendo los campos indicados.
  ///
  /// No puede devolver los filtros a nulo, porque un argumento nulo
  /// significa no cambiar. Para limpiar un filtro se usan los metodos
  /// del notificador, que construyen estado nuevo.
  UsersState copyWith({
    AsyncValue<List<UserEntity>>? users,
    String? searchQuery,
    bool? isUpdating,
    AccountStatus? statusFilter,
    UserRole? roleFilter,
  }) {
    return UsersState(
      users: users ?? this.users,
      searchQuery: searchQuery ?? this.searchQuery,
      isUpdating: isUpdating ?? this.isUpdating,
      statusFilter: statusFilter ?? this.statusFilter,
      roleFilter: roleFilter ?? this.roleFilter,
    );
  }

  /// Usuarios que pasan los filtros activos, en el orden cargado.
  ///
  /// El filtrado es en cliente porque el repositorio ya trae la lista
  /// completa. Es puro, asi que se prueba sin notificador ni red.
  List<UserEntity> get filteredUsers {
    final loaded = users.value ?? const <UserEntity>[];
    return loaded.where((u) {
      if (statusFilter != null && u.status != statusFilter) {
        return false;
      }
      if (roleFilter != null && u.role != roleFilter) {
        return false;
      }
      return true;
    }).toList();
  }
}

/// Notificador encargado de gestionar usuarios, roles y estados.
class UsersNotifier extends Notifier<UsersState> {
  /// Crea el notificador sin dependencias externas directas.
  UsersNotifier();

  /// Temporizador de espera para no consultar en cada tecla.
  Timer? _debounce;

  @override
  UsersState build() {
    ref.onDispose(() => _debounce?.cancel());
    unawaited(Future<void>.microtask(loadUsers));
    return const UsersState();
  }

  /// Expone el estado actual para lectura controlada.
  UsersState get currentState => state;

  UserRepository get _repository => ref.read(userRepositoryProvider);

  /// Crea una cuenta activa con rotación obligatoria y recarga la lista.
  ///
  /// Devuelve el fallo tipado como mensaje sin mutar el estado a error,
  /// porque la sección sigue viva y quien avisa es el formulario.
  Future<({String? error, bool created})> createUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
    required String tempPassword,
  }) async {
    state = state.copyWith(isUpdating: true);
    final result = await _repository.createUser(
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
      tempPassword: tempPassword,
    );
    state = state.copyWith(isUpdating: false);
    return result.fold(
      (failure) => (error: failure.message, created: false),
      (_) {
        unawaited(loadUsers());
        return (error: null, created: true);
      },
    );
  }

  /// Carga la lista de usuarios desde el repositorio.
  Future<void> loadUsers({String? search}) async {
    final query = search ?? state.searchQuery;
    state = state.copyWith(users: const AsyncValue.loading());

    final result = await _repository.getAllUsers(search: query);

    result.fold(
      (failure) {
        state = state.copyWith(
          users: AsyncValue.error(failure.message, StackTrace.current),
        );
      },
      (data) {
        state = state.copyWith(users: AsyncValue.data(data));
      },
    );
  }

  /// Actualiza el termino de busqueda y recarga tras una pausa.
  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(loadUsers(search: query));
    });
  }

  /// Fija el filtro de estado de cuenta. Nulo significa todos.
  ///
  /// Construye estado nuevo en lugar de copiar, porque la copia no
  /// puede devolver el filtro a nulo y limpiarlo quedaria imposible.
  void updateStatusFilter(AccountStatus? value) {
    state = UsersState(
      users: state.users,
      searchQuery: state.searchQuery,
      isUpdating: state.isUpdating,
      roleFilter: state.roleFilter,
      statusFilter: value,
    );
  }

  /// Fija el filtro de rol. Nulo significa todos.
  void updateRoleFilter(UserRole? value) {
    state = UsersState(
      users: state.users,
      searchQuery: state.searchQuery,
      isUpdating: state.isUpdating,
      statusFilter: state.statusFilter,
      roleFilter: value,
    );
  }

  /// Parchea una entidad confirmada dentro de la lista cargada.
  ///
  /// El servidor ya aceptó la escritura, así que volver a preguntar por la
  /// lista entera solo cuesta un parpadeo de esqueletos y perder la
  /// posición de trabajo. El botón de refrescar sigue siendo la vía para
  /// pedir verdad fresca del servidor.
  void _patchLoaded(String userId, UserEntity Function(UserEntity) edit) {
    final current = state.users.value;
    if (current == null) {
      return;
    }
    state = state.copyWith(
      users: AsyncValue.data(
        current.map((u) => u.id == userId ? edit(u) : u).toList(),
      ),
    );
  }

  /// Cambia el rol de un usuario y parchea el estado sin recargar.
  ///
  /// El servidor ya aceptó la escritura, así que no se pregunta de nuevo
  /// por la lista entera. La entidad se actualiza en el estado cargado
  /// con el rol nuevo, y el botón de refrescar sigue siendo la vía para
  /// pedir verdad fresca del servidor.
  Future<bool> updateUserRole(String userId, UserRole newRole) async {
    state = state.copyWith(isUpdating: true);

    final result = await _repository.updateUserRole(
      userId: userId,
      newRole: newRole,
    );

    final success = result.fold(
      (failure) {
        state = state.copyWith(isUpdating: false);
        return false;
      },
      (_) {
        _patchLoaded(
          userId,
          (u) => UserEntity(
            id: u.id,
            username: u.username,
            email: u.email,
            firstName: u.firstName,
            lastName: u.lastName,
            role: newRole,
            status: u.status,
            profilePhoto: u.profilePhoto,
            created: u.created,
            updated: u.updated,
            passwordChangeRequired: u.passwordChangeRequired,
          ),
        );
        state = state.copyWith(isUpdating: false);
        return true;
      },
    );

    return success;
  }

  /// Cambia el estado de un usuario y parchea el estado sin recargar.
  Future<bool> updateUserStatus(String userId, AccountStatus newStatus) async {
    state = state.copyWith(isUpdating: true);

    final result = await _repository.updateUserStatus(
      userId: userId,
      newStatus: newStatus,
    );

    final success = result.fold(
      (failure) {
        state = state.copyWith(isUpdating: false);
        return false;
      },
      (_) {
        _patchLoaded(
          userId,
          (u) => UserEntity(
            id: u.id,
            username: u.username,
            email: u.email,
            firstName: u.firstName,
            lastName: u.lastName,
            role: u.role,
            status: newStatus,
            profilePhoto: u.profilePhoto,
            created: u.created,
            updated: u.updated,
            passwordChangeRequired: u.passwordChangeRequired,
          ),
        );
        state = state.copyWith(isUpdating: false);
        return true;
      },
    );

    return success;
  }

  /// Cambia el estado de varias cuentas y parchea sin recargar.
  ///
  /// Aporta el escritor real a la funcion pura de lote y mantiene la
  /// marca de actualizacion durante todo el recorrido. Solo se parchean
  /// las escrituras confirmadas: el cierre del escritor anota los
  /// identificadores que el repositorio acepto, porque la funcion pura
  /// devuelve conteos y no identificadores. Parchear tambien los fallos
  /// mentiria en la lista con un estado que el servidor rechazo.
  Future<BulkStatusOutcome> updateUsersStatus(
    List<UserEntity> targets,
    AccountStatus newStatus,
  ) async {
    state = state.copyWith(isUpdating: true);
    final writtenIds = <String>[];
    final outcome = await applyBulkStatus(
      users: targets,
      target: newStatus,
      write: (id, status) async {
        final result = await _repository.updateUserStatus(
          userId: id,
          newStatus: status,
        );
        final ok = result.isRight;
        if (ok) {
          writtenIds.add(id);
        }
        return ok;
      },
    );
    for (final id in writtenIds) {
      _patchLoaded(
        id,
        (u) => UserEntity(
          id: u.id,
          username: u.username,
          email: u.email,
          firstName: u.firstName,
          lastName: u.lastName,
          role: u.role,
          status: newStatus,
          profilePhoto: u.profilePhoto,
          created: u.created,
          updated: u.updated,
          passwordChangeRequired: u.passwordChangeRequired,
        ),
      );
    }
    state = state.copyWith(isUpdating: false);
    return outcome;
  }
}

/// Resultado de un cambio de estado aplicado a varias cuentas.
typedef BulkStatusOutcome = ({int updated, int failed, int skipped});

/// Aplica un estado a varias cuentas con las reglas de lote acordadas.
///
/// Salta a quien ya esta en el estado destino, continua ante fallo y
/// devuelve los conteos reales. Es pura porque recibe el escritor, asi
/// que las reglas se prueban sin red ni proveedor.
Future<BulkStatusOutcome> applyBulkStatus({
  required List<UserEntity> users,
  required AccountStatus target,
  required Future<bool> Function(String userId, AccountStatus status) write,
}) async {
  var updated = 0;
  var failed = 0;
  var skipped = 0;
  for (final user in users) {
    if (user.status == target) {
      skipped++;
      continue;
    }
    if (await write(user.id, target)) {
      updated++;
    } else {
      failed++;
    }
  }
  return (updated: updated, failed: failed, skipped: skipped);
}
