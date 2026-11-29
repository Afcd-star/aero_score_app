// lib/src/features/competitors/presentation/widgets/competitor_list_view.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/competitors/data/di/'
    'competitors_providers.dart';
import 'package:aero_score_app/src/features/competitors/domain/entities/'
    'competitor_entity.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_badge.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/aero_menu.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vista de lista de competidores.
class CompetitorListView extends ConsumerWidget {
  /// Crea la vista con acciones de edición y eliminación.
  const CompetitorListView({
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// Acción solicitada al editar un competidor.
  final void Function(CompetitorEntity) onEdit;

  /// Acción solicitada al eliminar un competidor por identificador.
  final void Function(String) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(competitorListProvider);

    return state.when(
      loading: _buildSkeleton,
      error: (error, _) => _buildError(context, error.toString()),
      data: (competitors) {
        if (competitors.isEmpty) {
          return _buildEmptyState(context);
        }
        return _buildList(competitors, context);
      },
    );
  }

  Widget _buildSkeleton() {
    return Column(
      children: List.generate(
        3,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: AeroSkeleton(height: 100),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.error),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Error: $error',
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const AeroEmptyState(
      icon: Icons.people_outline,
      title: 'No hay competidores registrados',
      message: 'Crea tu primer competidor para comenzar.',
    );
  }

  Widget _buildList(
    List<CompetitorEntity> competitors,
    BuildContext context,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: competitors.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildCompetitorCard(competitors[index], context);
      },
    );
  }

  Widget _buildCompetitorCard(
    CompetitorEntity competitor,
    BuildContext context,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return AeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.getGlowGradient(),
                  shape: BoxShape.circle,
                ),
                // Primitiva legítima: el icono vive sobre el degradado
                // de marca, que no sigue el brillo, así que el color es
                // blanco fijo en ambos modos.
                child: const Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      competitor.fullName,
                      style: AppTextStyles.baseTextTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'CI: ${competitor.nationalId}',
                      style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      competitor.categoryLabel,
                      style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Estado:',
                    style: AppTextStyles.baseTextTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AeroBadge(
                    label: _getStatusLabel(competitor.status),
                    variant: _getStatusVariant(competitor.status),
                    size: BadgeSize.small,
                  ),
                ],
              ),
              AeroMenu(
                tooltip: 'Acciones del competidor',
                trigger: Icon(
                  Icons.more_vert,
                  color: scheme.onSurfaceVariant,
                  size: 22,
                ),
                items: const [
                  AeroMenuItem(
                    value: 'edit',
                    label: 'Editar',
                    icon: Icons.edit_outlined,
                  ),
                  AeroMenuItem(
                    value: 'delete',
                    label: 'Eliminar',
                    icon: Icons.delete_outline,
                    destructive: true,
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit(competitor);
                    case 'delete':
                      onDelete(competitor.id);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  BadgeVariant _getStatusVariant(CompetitorStatus status) {
    return switch (status) {
      CompetitorStatus.active => BadgeVariant.success,
      CompetitorStatus.inactive => BadgeVariant.secondary,
      CompetitorStatus.suspended => BadgeVariant.destructive,
    };
  }

  String _getStatusLabel(CompetitorStatus status) {
    return switch (status) {
      CompetitorStatus.active => 'Activo',
      CompetitorStatus.inactive => 'Inactivo',
      CompetitorStatus.suspended => 'Suspendido',
    };
  }
}
