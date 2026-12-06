import 'package:aero_score_app/src/features/auth/data/models/user_model.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/'
    'account_status.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

UserModel _model({bool flag = false}) => UserModel(
  id: 'a',
  username: 'u',
  email: 'u@x.cu',
  firstName: 'N',
  lastName: 'A',
  role: UserRole.coach,
  status: AccountStatus.active,
  passwordChangeRequired: flag,
);

/// Punto de entrada de la suite de la bandera de cambio de contraseña.
void main() {
  group('passwordChangeRequired', () {
    test('por defecto es falsa', () {
      expect(_model().passwordChangeRequired, isFalse);
    });

    test('toEntity conserva la bandera verdadera', () {
      expect(_model(flag: true).toEntity().passwordChangeRequired, isTrue);
    });
  });
}
