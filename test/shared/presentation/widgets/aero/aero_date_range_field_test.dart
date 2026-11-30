// test/shared/presentation/widgets/aero/aero_date_range_field_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_date_range_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Widget _host(DateTimeRange? value) {
  return MaterialApp(
    home: Scaffold(
      body: AeroDateRangeField(value: value, onChanged: (_) {}),
    ),
  );
}

void main() {
  // La pieza formatea en español, así que la prueba declara esa
  // localidad en vez de confiar en la de por defecto.
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  final rango = DateTimeRange(
    start: DateTime(2026, 11, 23),
    end: DateTime(2026, 11, 29),
  );

  testWidgets('muestra la pista cuando no hay rango', (tester) async {
    await tester.pumpWidget(_host(null));
    expect(find.text('Rango personalizado'), findsOneWidget);
  });

  testWidgets('resume el rango con mes abreviado en español', (tester) async {
    await tester.pumpWidget(_host(rango));
    expect(find.text('23 nov a 29 nov'), findsOneWidget);
  });

  testWidgets('no desborda a ancho estrecho', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(rango));
    expect(tester.takeException(), isNull);
  });
}
