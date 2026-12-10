// test/features/auth/presentation/providers/users_patch_test.dart
import 'package:aero_score_app/src/features/auth/data/di/auth_providers.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_user_repository.dart';

UserEntity _user(String id, {UserRole role = UserRole.coach}) => UserEntity(
  id: id,
  username: 'u$id',
  email: 'u$id@x.cu',
  firstName: 'N',
  lastName: 'A',
  role: role,
  status: AccountStatus.active,
);

/// Punto de entrada de la suite de parcheo en sitio del estado.
void main() {
  group('UsersNotifier.updateUserRole', () {
    test('parchea el rol sin recargar la lista', () async {
      final fake = FakeUserRepository(users: <UserEntity>[_user('a')]);
      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(usersProvider.notifier).loadUsers();

      final before = container.read(usersProvider).users.value;
      expect(before, hasLength(1));

      final success = await container
          .read(usersProvider.notifier)
          .updateUserRole('a', UserRole.judgeD);

      expect(success, isTrue);
      final after = container.read(usersProvider).users.value;
      expect(after, hasLength(1));
      expect(after!.single.role, UserRole.judgeD);
      expect(after.single.status, AccountStatus.active);
      expect(container.read(usersProvider).users.isLoading, isFalse);
    });
  });

  group('UsersNotifier.updateUserStatus', () {
    test('parchea el estado sin recargar la lista', () async {
      final fake = FakeUserRepository(users: <UserEntity>[_user('a')]);
      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(usersProvider.notifier).loadUsers();

      final success = await container
          .read(usersProvider.notifier)
          .updateUserStatus('a', AccountStatus.inactive);

      expect(success, isTrue);
      final after = container.read(usersProvider).users.value;
      expect(after!.single.status, AccountStatus.inactive);
      expect(after.single.role, UserRole.coach);
      expect(container.read(usersProvider).users.isLoading, isFalse);
    });
  });

  group('UsersNotifier.updateUsersStatus', () {
    test('parchea las entidades actualizadas sin recargar', () async {
      final fake = FakeUserRepository(
        users: <UserEntity>[_user('a'), _user('b')],
        failIds: <String>{'b'},
      );
      final container = ProviderContainer(
        overrides: [userRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await container.read(usersProvider.notifier).loadUsers();

      final outcome = await container
          .read(usersProvider.notifier)
          .updateUsersStatus(
            fake.users,
            AccountStatus.inactive,
          );

      expect(outcome.updated, 1);
      expect(outcome.failed, 1);
      final after = container.read(usersProvider).users.value;
      expect(
        after!.firstWhere((u) => u.id == 'a').status,
        AccountStatus.inactive,
      );
      expect(after.firstWhere((u) => u.id == 'b').status, AccountStatus.active);
      expect(container.read(usersProvider).users.isLoading, isFalse);
    });
  });
}
