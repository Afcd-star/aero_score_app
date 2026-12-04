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
/// Base medida al cerrar F-CAT, tras tensar los pisos que el frente de
/// adopción dejó flojos: cero hex fuera de la paleta, seis de Material no
/// primitivo y seis crudos de widget. El cierre de adopción bajó el crudo
/// de diez a seis, el Material de diecinueve a ocho y el hex de uno a
/// cero, pero los pisos del guarda se quedaron en uno, veintiséis y diez,
/// o sea no bloquearon esa ganancia. F-CAT retira además los dos tokens de
/// Material del diálogo de alerta, las dos fábricas muertas que cableaban
/// rojo y verde, y tensa los pisos a la medida real del árbol. Los seis de
/// Material viven en puntuación y en el enrutador, y los seis crudos igual.
/// La tarjeta de rol pasó su selector a hoja y quedó en cero crudo; el
/// resto aparcado es puntuación y enrutador.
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
      if (!ruta.contains('shared/presentation/widgets/aero') &&
          !ruta.contains('core/theme/')) {
        totalCrudo += contar(ruta, crudo);
      }
    }
    debugPrint('censo hex=$totalHex material=$totalMat crudo=$totalCrudo');
    expect(totalHex, lessThanOrEqualTo(0));
    expect(totalMat, lessThanOrEqualTo(6));
    expect(totalCrudo, lessThanOrEqualTo(6));
  });
}
