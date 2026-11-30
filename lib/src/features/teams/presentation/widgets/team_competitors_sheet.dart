// lib/src/features/teams/presentation/widgets/team_competitors_sheet.dart
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/competitors/presentation/providers/'
    'competitor_selector_provider.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_avatar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_sheet.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hoja modal que muestra el roster de competidores de un equipo.
///
/// Lee el roster desde el proveedor de selección de competidores y filtra
/// por los identificadores del equipo recibido. Superficie de
/// visualización, no de selección, pero comparte el tratamiento de las
/// cuatro hojas de selección: `AeroSheet` con encabezado de degradado de
/// la casa y altura de 0.95, `AeroSkeleton` durante la carga,
/// `AeroEmptyState` en vacío y error con acción de reintentar, y
/// `AeroAvatar` de dos iniciales en cada tesela.
///
/// El color de error ya no se cablea con la paleta sino con el esquema a
/// través de la pieza, coherente con las hojas de selección, que tampoco
/// pintan rojo de marca en sus estados vacíos.
class TeamCompetitorsSheet extends ConsumerWidget {
  /// Crea la hoja para el equipo indicado.
  const TeamCompetitorsSheet({
    required this.team,
    super.key,
  });

  /// Equipo cuyo roster se muestra en la hoja.
  final TeamEntity team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final competitorsAsync = ref.watch(competitorSelectionProvider);
    final competitorIds = team.competitorIds;

    return AeroSheet(
      title: 'Competidores del Equipo',
      subtitle: team.name,
      headerGradient: true,
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      onClose: () => Navigator.pop(context),
      child: competitorsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              AeroSkeleton(height: 72),
              SizedBox(height: 8),
              AeroSkeleton(height: 72),
              SizedBox(height: 8),
              AeroSkeleton(height: 72),
            ],
          ),
        ),
        error: (err, _) => AeroEmptyState(
          icon: Icons.error_outline,
          title: 'Error al cargar',
          message: err.toString(),
          action: AeroButton(
            label: 'Reintentar',
            onPressed: () => ref.invalidate(competitorSelectionProvider),
            variant: AeroButtonVariant.outline,
          ),
        ),
        data: (allCompetitors) {
          final teamCompetitors = allCompetitors
              .where((c) => competitorIds.contains(c.id))
              .toList();

          if (teamCompetitors.isEmpty) {
            return const AeroEmptyState(
              icon: Icons.people_outline,
              title: 'Este equipo no tiene competidores',
              message: 'Agrega competidores al equipo primero',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: teamCompetitors.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildCompetitorTile(teamCompetitors[index], context),
          );
        },
      ),
    );
  }

  Widget _buildCompetitorTile(
    CompetitorSelectionInfo competitor,
    BuildContext context,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          AeroAvatar(
            fallbackText: competitor.initials.isNotEmpty
                ? competitor.initials
                : '?',
            radius: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  competitor.fullName,
                  style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CI: ${competitor.nationalId}',
                  style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
