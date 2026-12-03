// lib/src/features/admin/presentation/views/sections/rules_section.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_section_card.dart';
import 'package:flutter/material.dart';

/// Tono semantico de una seccion del reglamento.
///
/// El color carga significado y no decoracion: marca para las normas
/// generales, informativo para el sistema de puntuacion, exito para las
/// categorias y destructivo para las penalizaciones.
enum _RuleTone { brand, info, success, destructive }

/// Seccion tipada del reglamento estatico.
class _RuleSection {
  /// Crea la seccion con titulo, tono e items.
  const _RuleSection({
    required this.title,
    required this.tone,
    required this.items,
  });

  /// Titulo visible de la seccion.
  final String title;

  /// Tono semantico que decide el par de contenedor y texto.
  final _RuleTone tone;

  /// Lineas de texto de la seccion.
  final List<String> items;
}

/// Datos estaticos del reglamento.
///
/// Deuda registrada: cuando exista coleccion de reglamento en el
/// backend, estos datos pasan a un repositorio y la seccion deja
/// de ser estatica.
class _RulesData {
  static const List<_RuleSection> sections = <_RuleSection>[
    _RuleSection(
      title: 'Normas Generales',
      tone: _RuleTone.brand,
      items: [
        'Los competidores deben presentarse 30 minutos antes del evento',
        'El vestuario debe cumplir con las normas de la federación',
        'Cada presentación tiene un tiempo máximo de 2 minutos',
        'No se permite el uso de elementos no autorizados',
      ],
    ),
    _RuleSection(
      title: 'Sistema de Puntuación',
      tone: _RuleTone.info,
      items: [
        'Ejecución técnica: 40%',
        'Expresión artística: 30%',
        'Dificultad: 30%',
      ],
    ),
    _RuleSection(
      title: 'Categorías',
      tone: _RuleTone.success,
      items: [
        'Juvenil: 12 a 15 años',
        'Senior: 16 a 18 años',
        'Elite: 19 años o más',
      ],
    ),
    _RuleSection(
      title: 'Penalizaciones',
      tone: _RuleTone.destructive,
      items: [
        'Salida fuera del tapiz: \u002D0.3 puntos',
        'Caída del aparato: \u002D0.5 puntos',
        'Vestuario incorrecto: \u002D0.3 puntos',
        'Exceso de tiempo: \u002D0.3 puntos por cada 5 segundos',
      ],
    ),
  ];
}

/// Seccion de reglamento de la competicion.
///
/// Presenta las normas en tarjetas tipadas con pares semanticos de
/// contenedor y texto medidos por modo, en vez de degradados al sesenta y
/// cinco por ciento con texto por defecto, cuyo contraste no estaba
/// medido. Decision del autor: contraste garantizado aunque se pierda el
/// degradado. El contenido es estatico hasta que exista coleccion de
/// reglamento en el backend.
class RulesSection extends StatelessWidget {
  /// Crea la seccion de reglamento.
  const RulesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AeroSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppColors.getGlowGradient(),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(24),
                        ),
                      ),
                      // Primitiva legitima: icono blanco sobre degradado
                      // de marca fijo.
                      child: const Icon(
                        Icons.description,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reglamento',
                            style: AppTextStyles.baseTextTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Normas y regulaciones de la competición',
                            style: AppTextStyles.baseTextTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ..._RulesData.sections.asMap().entries.map((entry) {
                  final index = entry.key;
                  final section = entry.value;
                  final isLast = index == _RulesData.sections.length - 1;
                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                    child: _buildSectionCard(
                      title: section.title,
                      tone: section.tone,
                      items: section.items,
                      isDark: isDark,
                      scheme: scheme,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Resuelve el par de contenedor y texto del tono, por modo.
  ///
  /// Los pares son los mismos tokens medidos que usa la insignia del
  /// catalogo, asi que el texto de cada tarjeta pasa el umbral sin
  /// depender de alfas apiladas.
  (Color, Color) _tonePair(_RuleTone tone, bool isDark) {
    return switch (tone) {
      _RuleTone.brand => (
        isDark
            ? AppColors.brandSoftBackgroundDark
            : AppColors.brandSoftBackgroundLight,
        isDark
            ? AppColors.brandSoftForegroundDark
            : AppColors.brandSoftForegroundLight,
      ),
      _RuleTone.info => (
        isDark ? AppColors.infoContainerDark : AppColors.infoContainerLight,
        isDark ? AppColors.infoOnContainerDark : AppColors.infoOnContainerLight,
      ),
      _RuleTone.success => (
        isDark
            ? AppColors.successContainerDark
            : AppColors.successContainerLight,
        isDark
            ? AppColors.successOnContainerDark
            : AppColors.successOnContainerLight,
      ),
      _RuleTone.destructive => (
        isDark
            ? AppColors.destructiveContainerDark
            : AppColors.destructiveContainerLight,
        isDark
            ? AppColors.destructiveOnContainerDark
            : AppColors.destructiveOnContainerLight,
      ),
    };
  }

  Widget _buildSectionCard({
    required String title,
    required _RuleTone tone,
    required List<String> items,
    required bool isDark,
    required ColorScheme scheme,
  }) {
    final (background, foreground) = _tonePair(tone, isDark);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        // Borde decorativo con el mismo criterio que la insignia del
        // catalogo: el acento del par atenuado, no un color nuevo.
        border: Border.all(color: foreground.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.baseTextTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•',
                    style: AppTextStyles.baseTextTheme.bodyLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
