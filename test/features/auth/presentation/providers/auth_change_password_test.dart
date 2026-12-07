// test/features/auth/presentation/providers/auth_change_password_test.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/features/auth/presentation/providers/'
    'auth_notifier.dart';
import 'package:either_dart/either.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_auth_repository.dart';

UserEntity _user({bool flag = false}) => UserEntity(
  id: 'a',
  username: 'u',
  email: 'u@x.cu',
  firstName: 'N',
  lastName: 'A',
  role: UserRole.coach,
  status: AccountStatus.active,
  passwordChangeRequired: flag,
);

/// Punto de entrada de la suite del cambio de contraseña.
void main() {
  group('AuthNotifier.changePassword', () {
    test('exito deja autenticado con la bandera baja', () async {
      final fake = FakeAuthRepository(
        changeResult: Right<Failure, UserEntity>(_user()),
      );
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);

      final outcome = await container
          .read(authProvider.notifier)
          .changePassword(
            oldPassword: 'Vieja12345!',
            newPassword: 'Nueva12345!',
            passwordConfirm: 'Nueva12345!',
          );

      expect(outcome.changed, isTrue);
      expect(outcome.error, isNull);
      final state = container.read(authProvider);
      expect(state, isA<AuthSuccess>());
      expect((state as AuthSuccess).user.passwordChangeRequired, isFalse);
      expect(fake.received.single, 'Vieja12345!|Nueva12345!|Nueva12345!');
    });

    test('fallo no muta el estado y devuelve el mensaje', () async {
      final fake = FakeAuthRepository(
        changeResult: const Left<Failure, UserEntity>(
          AuthFailure.credentials(
            message:
                'La contraseña actual no '
                'es correcta.',
          ),
        ),
      );
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);

      final outcome = await container
          .read(authProvider.notifier)
          .changePassword(
            oldPassword: 'mala',
            newPassword: 'Nueva12345!',
            passwordConfirm: 'Nueva12345!',
          );

      expect(outcome.changed, isFalse);
      expect(outcome.error, 'La contraseña actual no es correcta.');
      expect(container.read(authProvider), isA<AuthInitial>());
    });
  });
}
