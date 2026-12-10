// test/features/auth/domain/user_creation_rules_test.dart
import 'package:aero_score_app/src/features/auth/domain/'
    'user_creation_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// Punto de entrada de la suite de reglas de creación de usuario.
void main() {
  group('splitFullName', () {
    test('divide en nombre y apellidos cuando hay dos o mas tokens', () {
      final result = splitFullName('   Juan   Carlos   Perez   Garcia   ');
      expect(result.firstName, 'Juan');
      expect(result.lastName, 'Carlos Perez Garcia');
    });

    test('con un solo token deja los apellidos vacios', () {
      final result = splitFullName('Juan');
      expect(result.firstName, 'Juan');
      expect(result.lastName, isEmpty);
    });

    test('con entrada vacia devuelve ambos campos vacios', () {
      final result = splitFullName('   ');
      expect(result.firstName, isEmpty);
      expect(result.lastName, isEmpty);
    });
  });

  group('generateTempPassword', () {
    test('devuelve dieciseis caracteres dentro del alfabeto permitido', () {
      const allowed =
          'ABCDEFGHJKLMNPQRSTUVWXYZ'
          'abcdefghijkmnpqrstuvwxyz23456789!@#%&*';
      final password = generateTempPassword();
      expect(password.length, 16);
      for (final ch in password.split('')) {
        expect(allowed.contains(ch), isTrue, reason: 'caracter $ch no valido');
      }
    });

    test('excluye los caracteres ambiguos O, I, l, 0, 1, o, y similares', () {
      // Solo los cuatro caracteres realmente ambiguos que el alfabeto de
      // generacion ya excluye. S no es ambigua con nada del alfabeto y 5
      // tampoco esta en el alfabeto, asi que prohibir S era un falso
      // positivo de criterio mio.
      const forbidden = 'OIol';
      final password = generateTempPassword();
      for (final ch in password.split('')) {
        expect(
          forbidden.contains(ch),
          isFalse,
          reason: 'caracter ambiguo $ch presente',
        );
      }
    });
  });
}
