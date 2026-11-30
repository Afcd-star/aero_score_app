// lib/src/features/events/presentation/widgets/judge_selection_sheet.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_entity.dart';
import 'package:aero_score_app/src/features/auth/domain/entities/user_role.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_avatar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_sheet.dart';
import 'package:flutter/material.dart';

typedef JudgeSelectionCallback = void Function(String? selectedJudgeId);

enum JudgeRoleFilter {
  principal('Juez Principal', UserRole.judgeP),
  artistry('Juez de Arte', UserRole.judgeA),
  difficulty('Juez de Dificultad', UserRole.judgeD),
  execution('Juez de Ejecución', UserRole.judgeE);

  const JudgeRoleFilter(this.label, this.requiredRole);

  final String label;
  final UserRole requiredRole;
}

/// Hoja de selección de juez con estado temporal.
///
/// Adopta el catálogo: AeroSheet plano con subtítulo, AeroAvatar de dos
/// iniciales, AeroEmptyState cuando no hay jueces disponibles, y
/// AeroButton en el pie de confirmación.
class JudgeSelectionSheet extends StatefulWidget {
  /// Crea la hoja con sus jueces, filtro y devolución.
  const JudgeSelectionSheet({
    required this.allJudges,
    required this.roleFilter,
    required this.excludedJudgeIds,
    required this.onConfirm,
    super.key,
    this.initiallySelectedId,
  });

  final List<UserEntity> allJudges;
  final JudgeRoleFilter roleFilter;
  final String? initiallySelectedId;
  final Set<String> excludedJudgeIds;
  final JudgeSelectionCallback onConfirm;

  @override
  State<JudgeSelectionSheet> createState() => _JudgeSelectionSheetState();
}

class _JudgeSelectionSheetState extends State<JudgeSelectionSheet> {
  late String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initiallySelectedId;
  }

  @override
  Widget build(BuildContext context) {
    final availableJudges = widget.allJudges.where((judge) {
      final isCorrectRole = judge.role == widget.roleFilter.requiredRole;
      final isNotExcluded = !widget.excludedJudgeIds.contains(judge.id);
      final isNotSelf = judge.id != widget.initiallySelectedId;
      return isCorrectRole && (isNotExcluded || isNotSelf);
    }).toList();

    final hasSelection = _selectedId != null;
    final totalDisponibles = widget.allJudges
        .where((j) => j.role == widget.roleFilter.requiredRole)
        .length;

    return AeroSheet(
      title: widget.roleFilter.label,
      subtitle: '$totalDisponibles jueces disponibles',
      headerGradient: true,
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      onClose: () => Navigator.pop(context),
      actions: [
        if (hasSelection && widget.initiallySelectedId != null) ...[
          AeroButton(
            label: 'Deseleccionar',
            onPressed: () => setState(() => _selectedId = null),
            variant: AeroButtonVariant.outline,
            icon: const Icon(Icons.clear, size: 18),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: AeroButton(
            label: hasSelection
                ? 'Confirmar selección'
                : 'Continuar sin seleccionar',
            onPressed: () {
              widget.onConfirm(_selectedId);
              Navigator.pop(context);
            },
            fullWidth: true,
          ),
        ),
      ],
      child: availableJudges.isEmpty
          ? const AeroEmptyState(
              icon: Icons.person_off_outlined,
              title: 'No hay jueces disponibles',
              message:
                  'Todos los jueces de este rol ya están '
                  'asignados a otros puestos',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: availableJudges.length,
              itemBuilder: (ctx, i) {
                final judge = availableJudges[i];
                final isSelected = judge.id == _selectedId;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.fuchsia.withValues(alpha: 0.08)
                        : Theme.of(context).colorScheme.surfaceContainerHighest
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
                      onTap: () => setState(() => _selectedId = judge.id),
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
                                      : Theme.of(context).colorScheme.outline,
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
                              fallbackText:
                                  '${judge.firstName[0]}${judge.lastName[0]}',
                              radius: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${judge.firstName} ${judge.lastName}',
                                    style: AppTextStyles.baseTextTheme.bodyLarge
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
                                    judge.email,
                                    style: AppTextStyles.baseTextTheme.bodySmall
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
    );
  }
}
