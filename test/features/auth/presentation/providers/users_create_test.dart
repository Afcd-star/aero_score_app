// test/features/auth/presentation/providers/users_create_test.dart
import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_user_repository.dart';

UserEntity _user(String id) => UserEntity(
  id: id,
  username: 'u$id',
  email: 'u$id@x.cu',
  firstName: 'N',
  lastName: 'A',
  role: UserRole.coach,
  status: AccountStatus.active,
);

/// Punto de entrada de la suite de creación de usuario por el notificador.
void main() {
  group('UsersNotifier.createUser', () {
    test('exito devuelve created verdadero y registra el cuerpo', () async {
      final fake = FakeUserRepository(users: <UserEntity>[_user('a')]);
      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(usersProvider.notifier).loadUsers();

      final outcome = await container
          .read(usersProvider.notifier)
          .createUser(
            username: 'nuevo',
            email: 'nuevo@x.cu',
            firstName: 'Nuevo',
            lastName: 'Usuario',
            role: UserRole.judgeD,
            tempPassword: 'Temp12345!abcdef',
          );

      expect(outcome.created, isTrue);
      expect(outcome.error, isNull);
      expect(fake.created, hasLength(1));
      expect(fake.created.single.username, 'nuevo');
      expect(fake.created.single.email, 'nuevo@x.cu');
      expect(fake.created.single.firstName, 'Nuevo');
      expect(fake.created.single.lastName, 'Usuario');
      expect(fake.created.single.role, UserRole.judgeD);
      expect(fake.created.single.status, AccountStatus.active);
      expect(fake.created.single.passwordChangeRequired, isTrue);
    });

    test('fallo devuelve el mensaje sin mutar estado a error', () async {
      final fake = FakeUserRepository(
        users: <UserEntity>[_user('a')],
        createFailure: const ServerFailure(message: 'Ya existe ese usuario.'),
      );
      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(usersProvider.notifier).loadUsers();

      final outcome = await container
          .read(usersProvider.notifier)
          .createUser(
            username: 'duplicado',
            email: 'dup@x.cu',
            firstName: 'Dup',
            lastName: 'User',
            role: UserRole.coach,
            tempPassword: 'Temp12345!abcdef',
          );

      expect(outcome.created, isFalse);
      expect(outcome.error, 'Ya existe ese usuario.');
      final loaded = container.read(usersProvider).users.value;
      expect(loaded, hasLength(1));
      expect(fake.created, isEmpty);
    });
  });
}
