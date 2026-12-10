// lib/src/features/auth/data/repositories/user_repository_impl.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/core/utils/pocketbase_filter.dart';
import 'package:aero_score_app/src/features/auth/'
    'data/models/user_model.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/features/auth/'
    'domain/entities/user_entity.dart';
import 'package:aero_score_app/src/features/auth/'
    'domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/'
    'domain/repositories/user_repository.dart';
import 'package:either_dart/either.dart';
import 'package:pocketbase/pocketbase.dart';

/// Repositorio de datos para la gestión de usuarios.
class UserRepositoryImpl implements UserRepository {
  /// Crea el repositorio con el cliente de PocketBase.
  UserRepositoryImpl(this._client);
  final PocketBase _client;

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers({
    String? search,
  }) async {
    try {
      String? filter;
      if (search != null && search.isNotEmpty) {
        final s = escapeFilterValue(search);
        filter =
            '(username ~ "$s") || (email ~ "$s") || '
            '(firstName ~ "$s") || (lastName ~ "$s")';
      }

      final records = await _client
          .collection('users')
          .getFullList(
            sort: '-created',
            filter: filter,
          );

      final users = records
          .map((record) => UserModel.fromPocketBase(record).toEntity())
          .toList();

      return Right(users);
    } on ClientException catch (e) {
      final responseData = e.response;
      final errorMessage = responseData['message'] as String? ?? e.toString();
      return Left(ServerFailure(message: errorMessage));
    } on Exception catch (e) {
      return Left(ServerFailure(message: 'Error inesperado: $e'));
    }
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
    try {
      final record = await _client
          .collection('users')
          .create(
            body: {
              'username': username,
              'email': email,
              'firstName': firstName,
              'lastName': lastName,
              'role': role.value,
              'status': AccountStatus.active.storageValue,
              'password': tempPassword,
              'passwordConfirm': tempPassword,
              'passwordChangeRequired': true,
            },
          );
      return Right(UserModel.fromPocketBase(record).toEntity());
    } on ClientException catch (e) {
      final data = e.response['data'];
      if (data is Map && data.containsKey('username')) {
        return const Left(
          ServerFailure(message: 'Ya existe una cuenta con ese usuario.'),
        );
      }
      if (data is Map && data.containsKey('email')) {
        return const Left(
          ServerFailure(message: 'Ya existe una cuenta con ese correo.'),
        );
      }
      final raw = e.response['message'];
      final message = raw is String ? raw : 'No se pudo crear la cuenta.';
      return Left(ServerFailure(message: message));
    } on Exception catch (e) {
      return Left(ServerFailure(message: 'Error al crear el usuario: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserRole({
    required String userId,
    required UserRole newRole,
  }) async {
    try {
      await _client
          .collection('users')
          .update(
            userId,
            body: {
              'role': newRole.value,
            },
          );

      return const Right(null);
    } on ClientException catch (e) {
      final responseData = e.response;
      final errorMessage = responseData['message'] as String? ?? e.toString();
      return Left(ServerFailure(message: errorMessage));
    } on Exception catch (e) {
      return Left(ServerFailure(message: 'Error al actualizar rol: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserStatus({
    required String userId,
    required AccountStatus newStatus,
  }) async {
    try {
      await _client
          .collection('users')
          .update(
            userId,
            body: {
              'status': newStatus.storageValue,
            },
          );
      return const Right(null);
    } on ClientException catch (e) {
      final responseData = e.response;
      final errorMessage = responseData['message'] as String? ?? e.toString();
      return Left(ServerFailure(message: errorMessage));
    } on Exception catch (e) {
      return Left(ServerFailure(message: 'Error al actualizar estado: $e'));
    }
  }
}
