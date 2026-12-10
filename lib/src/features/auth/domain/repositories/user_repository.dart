// lib/src/features/auth/domain/repositories/user_repository.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:either_dart/either.dart';

abstract class UserRepository {
  /// Lista todos los usuarios (solo admin)
  Future<Either<Failure, List<UserEntity>>> getAllUsers({String? search});

  /// Actualiza el rol de un usuario
  Future<Either<Failure, void>> updateUserRole({
    required String userId,
    required UserRole newRole,
  });

  /// Actualiza el estado de un usuario
  Future<Either<Failure, void>> updateUserStatus({
    required String userId,
    required AccountStatus newStatus,
  });

  /// Crea una cuenta desde el panel de administración.
  ///
  /// Nace activa y con rotación de contraseña obligatoria, porque la
  /// aprobación existe para el registro público, no para quien ya está
  /// autenticado y autorizado. La temporal se genera en el cliente y se
  /// muestra una sola vez; el estado y la bandera los fija esta
  /// implementación a propósito, para que ningún llamador pueda crear
  /// una cuenta activa sin rotación.
  Future<Either<Failure, UserEntity>> createUser({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required UserRole role,
    required String tempPassword,
  });
}
