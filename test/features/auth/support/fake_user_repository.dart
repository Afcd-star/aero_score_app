// test/features/auth/support/fake_user_repository.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/domain/repositories/user_repository.dart';
import 'package:either_dart/either.dart';

/// Doble a mano del contrato de usuarios, con fallos configurables.
///
/// Registra los identificadores escritos para que las pruebas verifiquen
/// que el lote salta a quien ya esta en el estado destino, y las cuentas
/// creadas para verificar que el formulario envia los datos correctos.
class FakeUserRepository implements UserRepository {
  /// Crea el doble con su lista, sus identificadores que fallan y su fallo
  /// de creacion.
  FakeUserRepository({
    this.users = const <UserEntity>[],
    this.failIds = const <String>{},
    this.createFailure,
  });

  /// Lista que devuelve la carga.
  final List<UserEntity> users;

  /// Identificadores cuya escritura debe fallar.
  final Set<String> failIds;

  /// Fallo configurable de la creacion, nulo crea con exito.
  final Failure? createFailure;

  /// Identificadores escritos, en orden.
  final List<String> written = <String>[];

  /// Cuentas creadas, en orden.
  final List<UserEntity> created = <UserEntity>[];

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers({
    String? search,
  }) async {
    return Right<Failure, List<UserEntity>>(users);
  }

  @override
  Future<Either<Failure, void>> updateUserRole({
    required String userId,
    required UserRole newRole,
  }) async {
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, void>> updateUserStatus({
    required String userId,
    required AccountStatus newStatus,
  }) async {
    if (failIds.contains(userId)) {
      return const Left<Failure, void>(ServerFailure(message: 'fallo'));
    }
    written.add(userId);
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, UserEntity>> createUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
    required String tempPassword,
  }) async {
    if (createFailure != null) {
      return Left<Failure, UserEntity>(createFailure!);
    }
    final user = UserEntity(
      id: 'n${created.length}',
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
      status: AccountStatus.active,
      passwordChangeRequired: true,
    );
    created.add(user);
    return Right<Failure, UserEntity>(user);
  }
}
