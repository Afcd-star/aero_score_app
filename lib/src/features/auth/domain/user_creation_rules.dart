// lib/src/features/auth/domain/user_creation_rules.dart
import 'dart:math';

/// Divide un nombre completo en nombre y apellidos.
///
/// El primer token es el nombre y el resto, unido por espacios simples,
/// son los apellidos. Con un solo token los apellidos quedan vacíos, que
/// el esquema admite; el formulario exige dos tokens para no degradar la
/// tarjeta ni la lista. Es la casa canónica del partido: el registro lo
/// adopta en el frente de coherencia de mensajes, no se duplica allá.
({String firstName, String lastName}) splitFullName(String full) {
  final tokens = full
      .trim()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (tokens.isEmpty) {
    return (firstName: '', lastName: '');
  }
  return (firstName: tokens.first, lastName: tokens.skip(1).join(' '));
}

/// Genera una contraseña temporal de un solo uso.
///
/// Azar criptográfico y alfabeto sin caracteres ambiguos para que pueda
/// dictarse y copiarse sin error. No se persiste en ningún lado: vive
/// hasta que el diálogo de una sola vez la entrega.
String generateTempPassword({int length = 16}) {
  const alphabet =
      'ABCDEFGHJKLMNPQRSTUVWXYZ'
      'abcdefghijkmnpqrstuvwxyz23456789!@#%&*';
  final rnd = Random.secure();
  return List.generate(
    length,
    (_) => alphabet[rnd.nextInt(alphabet.length)],
  ).join();
}
