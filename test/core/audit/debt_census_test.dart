// test/core/audit/debt_census_test.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Censo de deuda de descableado y adopción.
///
/// Recorre el árbol con los mismos patrones de la auditoría y afirma que
/// ninguna familia supera la base medida. Cada frente de adopción
/// actualiza su base al cerrar, de modo que la deuda solo puede bajar; si
/// alguien la sube, el suite lo caza en verde.
///
/// Base medida tras cerrar F-AD1c: un hex fuera de la paleta, veintiséis
/// de Material no primitivo y treinta y nueve crudos de widget. El
/// indicador de carga crudo y el gris del vacío se fueron con la
/// migración del roster a AeroSkeleton y AeroEmptyState. La tesela de
/// avatar a mano con degradado y blanco, y el error cableado con la
/// paleta, se curaron por consistencia de catálogo sin mover el censo,
/// porque el instrumento no castiga white ni los degradados de AppColors.
///
/// El vehículo de una hoja no es deuda, lo es su contenido. Por esa regla
/// `DraggableScrollableSheet` nunca contó y `showModalBottomSheet` se
/// excluye ahora, alineando el patrón con la regla ya implícita: una hoja
/// abierta por el vehículo nativo que por dentro es `AeroSheet` no debe
/// contarse como crudo, y una hoja hecha a mano sigue cazándose por su
/// `Card`, `ListTile` o `CircularProgressIndicator` interno.
///
/// Las rutas se normalizan a barra normal antes de excluir, porque en
/// Windows el sistema de archivos devuelve barra invertida.
void main() {
  final archivos = Directory('lib/src')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.path.replaceAll(r'\', '/'))
      .toList();

  int contar(String ruta, RegExp r) =>
      r.allMatches(File(ruta).readAsStringSync()).length;

  final hex = RegExp(r'\b0x[0-9A-Fa-f]{8}\b');
  final material = RegExp(
    r'\bColors\.(grey|red|green|blue|orange|purple|teal|indigo|amber|'
    'brown|cyan|lime|pink|yellow|white70|black87|black54|black45|'
    r'black38|black26|black12)\b',
  );
  final crudo = RegExp(
    r'(?<![_A-Za-z])Card\s*\(|(?<![_A-Za-z])AlertDialog\s*\(|'
    r'(?<![_A-Za-z])CircularProgressIndicator\s*\(|'
    r'(?<![_A-Za-z])LinearProgressIndicator\s*\(|ScaffoldMessenger\s*\.|'
    r'(?<![_A-Za-z])PopupMenuButton\s*<|(?<![_A-Za-z])IconButton\s*\(|'
    r'(?<![_A-Za-z])TextButton\s*[.(]|(?<![_A-Za-z])ElevatedButton\s*[.(]|'
    r'(?<![_A-Za-z])FilledButton\s*[.(]|(?<![_A-Za-z])ListTile\s*\(|'
    r'(?<![_A-Za-z])CircleAvatar\s*\(|CheckboxListTile\s*\(|'
    r'(?<![_A-Za-z])TextField\s*\(',
  );

  test('la deuda no supera la base medida', () {
    var totalHex = 0;
    var totalMat = 0;
    var totalCrudo = 0;
    for (final ruta in archivos) {
      if (!ruta.endsWith('app_colors.dart')) {
        totalHex += contar(ruta, hex);
      }
      totalMat += contar(ruta, material);
      if (!ruta.contains('shared/presentation/widgets/aero')) {
        totalCrudo += contar(ruta, crudo);
      }
    }
    debugPrint('censo hex=$totalHex material=$totalMat crudo=$totalCrudo');
    expect(totalHex, lessThanOrEqualTo(1));
    expect(totalMat, lessThanOrEqualTo(26));
    expect(totalCrudo, lessThanOrEqualTo(39));
  });
}
