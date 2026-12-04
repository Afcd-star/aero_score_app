// lib/src/shared/presentation/widgets/aero/aero_background.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Fondo decorativo de nivel trabajo, con lavados radiales de brillo.
///
/// La base es oscura fija en ambos modos por decisión de marca: el modo
/// claro aclara tarjetas, campos y controles, nunca el casco. Los lavados
/// son degradados radiales que se desvanecen a transparente, sin bordes
/// duros ni raster que ampliar.
///
/// Contrato de tamaño: el fondo LLENA la caja que le dan, con ajuste
/// expandido, y no deja que su tamaño lo decida el contenido. Con ajuste
/// suelto y un contenedor sin hijo la pieza se colapsaba a cero, el color
/// base no se pintaba y el contenido del panel se medía en una caja
/// degenerada, lo que desbordaba su barra inferior y su columna. Por eso
/// exige restricciones acotadas, que es lo que entregan los tres
/// consumidores actuales, todos cuerpos de andamiaje o pilas acotadas.
///
/// El parámetro reducedGlow reduce la fuerza de los lavados de 0.3 a 0.2
/// y suprime el tercer lavado violeta, para superficies que necesitan
/// menos intensidad visual.
///
/// Regla de acoplamiento: como este fondo no sigue el brillo, todo lo
/// que se pinta encima, texto y barra de estado, usa color claro fijo y
/// no color de tema.
class AeroBackground extends StatelessWidget {
  /// Crea el fondo con su contenido y su variante de panel.
  const AeroBackground({
    required this.child,
    super.key,
    this.reducedGlow = false,
  });

  /// Contenido que se pinta sobre el fondo.
  final Widget child;

  /// Si es verdadero, reduce la fuerza de los lavados y suprime el tercero.
  final bool reducedGlow;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.backgroundBase),
        ..._buildGlowWashes(context),
        child,
      ],
    );
  }

  /// Lavados radiales que se desvanecen a transparente.
  ///
  /// Un degradado radial de color a transparente da el mismo aspecto de
  /// brillo difuso que un circulo desenfocado, sin imagen ni filtro, y
  /// por tanto sin costo de raster ni bordes duros.
  List<Widget> _buildGlowWashes(BuildContext context) {
    final strength = reducedGlow ? 0.2 : 0.3;

    return [
      Positioned(
        top: -160,
        left: -160,
        child: _wash(
          size: 480,
          strength: strength,
          inner: AppColors.glowViolet,
        ),
      ),
      Positioned(
        bottom: -220,
        right: -220,
        child: _wash(
          size: 640,
          strength: strength,
          inner: AppColors.glowFuchsia,
        ),
      ),
      if (!reducedGlow)
        Positioned(
          right: -140,
          top: MediaQuery.of(context).size.height * 0.30,
          child: _wash(
            size: 420,
            strength: strength * 0.7,
            inner: AppColors.glowViolet,
          ),
        ),
    ];
  }

  /// Un lavado circular que va del color al transparente.
  Widget _wash({
    required double size,
    required double strength,
    required Color inner,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            inner.withValues(alpha: strength),
            inner.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
