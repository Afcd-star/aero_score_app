// lib/src/features/events/presentation/widgets/team_selection_sheet.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/team_entity.dart';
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

typedef TeamSelectionCallback = void Function(List<String> selectedTeamIds);

/// Hoja de selección de equipos con estado temporal.
///
/// Adopta el catálogo: AeroSheet plano con subtítulo, AeroAvatar,
/// AeroSkeleton durante la carga, AeroEmptyState en error, y AeroButton
/// con gradiente en el pie de confirmación.
class TeamSelectionSheet extends StatelessWidget {
  /// Crea la hoja con sus equipos asíncronos y devolución.
  const TeamSelectionSheet({
    required this.teamsAsync,
    required this.initiallySelectedIds,
    required this.onConfirm,
    super.key,
  });

  final AsyncValue<List<TeamEntity>> teamsAsync;
  final List<String> initiallySelectedIds;
  final TeamSelectionCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AeroSheet(
      title: 'Seleccionar Equipos',
      subtitle: 'Equipos registrados',
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      headerGradient: true,
      onClose: () => Navigator.pop(context),
      child: teamsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        error: (err, stack) => AeroEmptyState(
          icon: Icons.error_outline,
          title: 'Error al cargar equipos',
          message: err.toString(),
        ),
        data: (teams) => _TeamListContent(
          teams: teams,
          initiallySelectedIds: initiallySelectedIds,
          onConfirm: onConfirm,
        ),
      ),
    );
  }
}

/// Widget interno con estado para manejar selección temporal.
class _TeamListContent extends StatefulWidget {
  const _TeamListContent({
    required this.teams,
    required this.initiallySelectedIds,
    required this.onConfirm,
  });

  final List<TeamEntity> teams;
  final List<String> initiallySelectedIds;
  final TeamSelectionCallback onConfirm;

  @override
  State<_TeamListContent> createState() => _TeamListContentState();
}

class _TeamListContentState extends State<_TeamListContent> {
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List<String>.from(widget.initiallySelectedIds);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: widget.teams.isEmpty
              ? const AeroEmptyState(
                  icon: Icons.sports_esports_outlined,
                  title: 'No hay equipos disponibles',
                  message: 'Crea un equipo primero',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: widget.teams.length,
                  itemBuilder: (ctx, i) {
                    final team = widget.teams[i];
                    final isSelected = _selectedIds.contains(team.id);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.fuchsia.withValues(alpha: 0.08)
                            : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.fuchsia.withValues(alpha: 0.5)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => setState(() {
                            if (isSelected) {
                              _selectedIds.remove(team.id);
                            } else {
                              _selectedIds.add(team.id);
                            }
                          }),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.fuchsia
                                          : Theme.of(
                                              context,
                                            ).colorScheme.outline,
                                      width: 2,
                                    ),
                                    color: isSelected
                                        ? AppColors.fuchsia
                                        : Colors.transparent,
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                AeroAvatar(
                                  fallbackText: team.name,
                                  radius: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        team.name,
                                        style: AppTextStyles
                                            .baseTextTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? AppColors.fuchsia
                                                  : Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        team.university,
                                        style: AppTextStyles
                                            .baseTextTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.fuchsia,
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: AeroButton(
            label: 'Confirmar (${_selectedIds.length})',
            onPressed: () {
              widget.onConfirm(_selectedIds);
              Navigator.pop(context);
            },
            gradient: AppColors.getGlowGradient(),
            fullWidth: true,
          ),
        ),
      ],
    );
  }
}
