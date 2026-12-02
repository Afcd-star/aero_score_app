// test/shared/presentation/widgets/aero/aero_background_test.dart
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guardas del contrato del fondo decorativo.
///
/// Un fondo debe llenar la caja que le dan, no dejar que su tamaño lo
/// decida el contenido. Con ajuste suelto y un contenedor sin hijo la
/// pieza se colapsaba a cero, el color base no se pintaba y el contenido
/// del panel se medía en una caja degenerada, lo que desbordaba su barra
/// inferior y su columna.
///
/// La segunda guarda reproduce la estructura del panel con la geometría
/// medida en el dispositivo, no con texto suelto. La fuente de pruebas
/// dibuja cada glifo como un cuadrado de un em, así que cuatro etiquetas
/// desnudas inflan su ancho y fabrican un desborde que no existe en la
/// aplicación. La geometría fija es inmune a esa métrica.
void main() {
  testWidgets('llena la caja recibida aunque el hijo sea minimo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: AeroBackground(child: SizedBox.shrink()),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(AeroBackground)),
      const Size(200, 100),
    );
  });

  testWidgets('la estructura del panel no desborda a ancho estrecho', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(408, 592);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Anchos medidos en el panel real para las cuatro entradas de la
    // barra inferior, con su alto de cuarenta y cuatro.
    const anchos = <double>[30, 44, 43, 65];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AeroBackground(
            isDashboard: true,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 76),
                  Expanded(child: Container()),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (final ancho in anchos)
                          SizedBox(width: ancho, height: 44),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
