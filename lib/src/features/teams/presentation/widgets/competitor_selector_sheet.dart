// lib/src/features/teams/presentation/widgets/competitor_selector_sheet.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/teams/presentation/providers/'
    'roster_availability_provider.dart';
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

/// Hoja de seleccion de nuevos competidores para el roster de un equipo.
///
/// Lista solo competidores disponibles derivados de autoridad: los que no
/// estan en ningun roster y los del propio equipo que se edita. Los miembros
/// actuales se excluyen porque se gestionan desde los chips del formulario.
class CompetitorSelectorSheet extends ConsumerStatefulWidget {
  /// Crea la hoja excluyendo miembros existentes y emitiendo nuevas altas.
  const CompetitorSelectorSheet({
    required this.alreadyInRosterIds,
    required this.currentTeamId,
    required this.onConfirm,
    super.key,
  });

  /// Identificadores que ya aparecen en el roster del formulario.
  final List<String> alreadyInRosterIds;

  /// Identificador del equipo en edicion, nulo al crear uno nuevo.
  final String? currentTeamId;

  /// Funcion que emite solo los identificadores nuevos seleccionados.
  final void Function(List<String>) onConfirm;

  @override
  ConsumerState<CompetitorSelectorSheet> createState() =>
      _CompetitorSelectorSheetState();
}

class _CompetitorSelectorSheetState
    extends ConsumerState<CompetitorSelectorSheet> {
  final List<String> _tempSelectedIds = <String>[];

  void _toggleCompetitor(String id) {
    setState(() {
      if (_tempSelectedIds.contains(id)) {
        _tempSelectedIds.remove(id);
      } else {
        _tempSelectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final competitorsAsync = ref.watch(
      rosterAvailabilityProvider(widget.currentTeamId),
    );

    return AeroSheet(
      title: 'Seleccionar Competidores',
      headerGradient: true,
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      onClose: () => Navigator.pop(context),
      actions: [
        Expanded(
          child: Text(
            '${_tempSelectedIds.length} seleccionado(s)',
            style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
        SizedBox(
          width: 160,
          child: AeroButton(
            label: 'Confirmar',
            onPressed: _tempSelectedIds.isEmpty
                ? null
                : () => widget.onConfirm(
                    List<String>.from(_tempSelectedIds),
                  ),
          ),
        ),
      ],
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
            onPressed: () => ref.invalidate(
              rosterAvailabilityProvider(widget.currentTeamId),
            ),
            variant: AeroButtonVariant.outline,
          ),
        ),
        data: (competitors) {
          final candidates = competitors
              .where((c) => !widget.alreadyInRosterIds.contains(c.id))
              .toList();
          if (candidates.isEmpty) {
            // El cuerpo del AeroSheet ya es un Expanded, asi que Center
            // centra vertical sin alturas magicas. La tarjeta con borde
            // es AeroEmptyState del catalogo, no una caja ajena al modal.
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: AeroEmptyState(
                  icon: Icons.people_outline,
                  title: 'No hay competidores para agregar',
                  message: widget.currentTeamId == null
                      ? 'No hay competidores libres; crea uno o libera uno '
                            'de otro equipo'
                      : 'No hay competidores adicionales disponibles. '
                            'Los miembros actuales se gestionan desde el '
                            'roster del formulario.',
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: candidates.length,
            itemBuilder: (context, index) {
              final comp = candidates[index];
              final isSelected = _tempSelectedIds.contains(comp.id);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.fuchsia.withValues(alpha: 0.08)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.3),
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
                    onTap: () => _toggleCompetitor(comp.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          AeroAvatar(
                            fallbackText: comp.initials.isNotEmpty
                                ? comp.initials
                                : '?',
                            radius: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comp.fullName,
                                  style: AppTextStyles.baseTextTheme.bodyLarge
                                      ?.copyWith(
                                        color: scheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'CI: ${comp.nationalId}',
                                  style: AppTextStyles.baseTextTheme.bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.fuchsia,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
