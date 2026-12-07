// lib/src/features/auth/domain/repositories/auth_repository.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_entity.dart';
import 'package:either_dart/either.dart';

/// Contrato de autenticación para el dominio.
/// ✅ No conoce Flutter, ni PocketBase, ni SharedPreferences.
/// ✅ Solo conoce Entidades y Fallos.
abstract class AuthRepository {
  /// Autentica usuario y contraseña contra el backend.
  Future<Either<Failure, UserEntity>> login(String username, String password);

  /// Registra un nuevo usuario.
  Future<Either<Failure, void>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
  });

  /// Método para obtener info del usuario (sin autenticar)
  Future<Either<Failure, UserEntity>> getUserInfo(String usernameOrEmail);

  /// Cierra sesión y limpia tokens locales.
  Future<void> logout();

  /// Intenta restaurar la sesión desde el almacenamiento local (Auto-login).
  Future<Either<Failure, UserEntity>> restoreSession();

  /// Cambia la contraseña del usuario autenticado y renueva su sesión.
  ///
  /// Envía la clave anterior, la nueva, su confirmación y la bandera de
  /// cambio obligatorio en falso en una sola petición, que es la única
  /// forma que la regla del backend permite al dueño. Reautentica con la
  /// clave nueva porque cambiarla invalida el token vigente.
  Future<Either<Failure, UserEntity>> changeOwnPassword({
    required String oldPassword,
    required String newPassword,
    required String passwordConfirm,
  });
}
