// lib/src/features/teams/presentation/widgets/team_list_view.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/core/theme/theme_helpers.dart';
import 'package:aero_score_app/src/features/teams/data/di/teams_providers.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lista de equipos activos con tarjetas de detalle y acciones.
///
/// Observa el notificador de lista y renderiza carga, error, vacío o
/// datos. Los cuatro estados usan piezas del catálogo: esqueleto,
/// contenedor de error del esquema, estado vacío y tarjeta.
class TeamListView extends ConsumerWidget {
  /// Crea la lista con las acciones de edición, borrado y consulta.
  const TeamListView({
    required this.onEdit,
    required this.onDelete,
    this.onAddTeam,
    super.key,
    this.onViewCompetitors,
  });

  /// Acción opcional para añadir equipo desde la propia lista.
  final VoidCallback? onAddTeam;

  /// Acción que abre la edición del equipo indicado.
  final void Function(TeamEntity) onEdit;

  /// Acción que solicita el borrado lógico del identificador dado.
  final void Function(String) onDelete;

  /// Acción opcional que abre la hoja del roster del equipo.
  final void Function(TeamEntity)? onViewCompetitors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(teamListProvider);

    return state.when(
      loading: _buildSkeleton,
      error: (error, _) => _buildError(context, error.toString()),
      data: (teams) =>
          teams.isEmpty ? _buildEmptyState() : _buildList(teams, context),
    );
  }

  Widget _buildSkeleton() {
    return Column(
      children: List.generate(
        3,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: AeroSkeleton(height: 280),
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

  Widget _buildEmptyState() {
    return const AeroEmptyState(
      icon: Icons.groups_outlined,
      title: 'No hay equipos registrados',
      message: 'Crea tu primer equipo para comenzar.',
    );
  }

  Widget _buildList(List<TeamEntity> teams, BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: teams.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _buildTeamCard(teams[index], context),
    );
  }

  Widget _buildTeamCard(TeamEntity team, BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final competitorCount = team.competitorIds.length;

    return AeroCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.getGlowGradient(),
                    shape: BoxShape.circle,
                  ),
                  // Primitiva legítima: el icono vive sobre el degradado
                  // de marca, que no sigue el brillo.
                  child: const Icon(
                    Icons.groups,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        style: AppTextStyles.baseTextTheme.titleMedium
                            ?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$competitorCount '
                        'competidor${competitorCount == 1 ? '' : 'es'}',
                        style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildDetailRow(
            context,
            Icons.location_on_outlined,
            team.university,
            scheme.onSurface,
          ),
          const SizedBox(height: 12),
          if (team.faculty != null && team.faculty!.isNotEmpty) ...[
            _buildDetailRow(
              context,
              Icons.school_outlined,
              team.faculty!,
              ThemeHelper.getFacultyColor(
                team.faculty!,
                isDark: scheme.brightness == Brightness.dark,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _buildDetailRow(
            context,
            Icons.person_outline,
            'Entrenador: ${team.coachName ?? "No asignado"}',
            scheme.onSurface,
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            context,
            Icons.email_outlined,
            team.email,
            scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AeroButton(
              label: 'Ver competidores ($competitorCount)',
              variant: AeroButtonVariant.brandSoft,
              fullWidth: true,
              trailingIcon: Icons.chevron_right,
              onPressed: onViewCompetitors != null
                  ? () => onViewCompetitors!(team)
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: AeroButton(
                    label: 'Editar',
                    onPressed: () => onEdit(team),
                    icon: const Icon(Icons.edit, size: 18),
                    gradient: AppColors.getGlowGradient(),
                  ),
                ),
                const SizedBox(width: 12),
                AeroButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  iconOnly: true,
                  variant: AeroButtonVariant.destructive,
                  onPressed: () => onDelete(team.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String text,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.fuchsia),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
