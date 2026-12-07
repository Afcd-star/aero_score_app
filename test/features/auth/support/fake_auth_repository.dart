// test/features/auth/support/fake_auth_repository.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/repositories/'
    'auth_repository.dart';
import 'package:either_dart/either.dart';

/// Doble a mano del contrato de autenticación para pruebas.
///
/// La restauración devuelve fallo para que el notificador arranque en
/// estado inicial y la prueba gobierne el estado con el cambio de clave.
class FakeAuthRepository implements AuthRepository {
  /// Crea el doble con el resultado del cambio de clave.
  FakeAuthRepository({required this.changeResult});

  /// Resultado que devuelve el cambio de clave.
  final Either<Failure, UserEntity> changeResult;

  /// Claves recibidas, en orden, para verificar el reenvío.
  final List<String> received = <String>[];

  @override
  Future<Either<Failure, UserEntity>> changeOwnPassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  }) async {
    received.add('$oldPassword|$newPassword|$passwordConfirm');
    return changeResult;
  }

  @override
  Future<Either<Failure, UserEntity>> login(
    String username,
    String password,
  ) async => const Left<Failure, UserEntity>(
    AuthFailure.sessionExpired(message: 'no usado'),
  );

  @override
  Future<Either<Failure, void>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
  }) async => const Right<Failure, void>(null);

  @override
  Future<Either<Failure, UserEntity>> getUserInfo(
    String usernameOrEmail,
  ) async => const Left<Failure, UserEntity>(
    AuthFailure.sessionExpired(message: 'no usado'),
  );

  @override
  Future<void> logout() async {}

  @override
  Future<Either<Failure, UserEntity>> restoreSession() async =>
      const Left<Failure, UserEntity>(
        AuthFailure.sessionExpired(message: 'sin sesión'),
      );
}
