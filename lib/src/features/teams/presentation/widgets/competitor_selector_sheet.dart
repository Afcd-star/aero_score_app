// lib/src/features/teams/presentation/widgets/competitor_selector_sheet.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/competitors/presentation/providers/'
    'competitor_selector_provider.dart';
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

/// Hoja independiente para selección de competidores.
///
/// Maneja su propio estado de selección temporal y emite el resultado final
/// al confirmar. Adopta el catálogo: AeroSheet con encabezado de degradado,
/// AeroAvatar de dos iniciales, AeroEmptyState cuando no hay competidores,
/// AeroSkeleton durante la carga, y AeroButton en el pie de confirmación.
class CompetitorSelectorSheet extends ConsumerStatefulWidget {
  /// Crea la hoja con la selección inicial y la función de confirmación.
  const CompetitorSelectorSheet({
    required this.initialSelectedIds,
    required this.onConfirm,
    super.key,
  });

  /// Identificadores de competidores ya seleccionados al abrir.
  final List<String> initialSelectedIds;

  /// Función que emite la lista confirmada al cerrar la hoja.
  final void Function(List<String>) onConfirm;

  @override
  ConsumerState<CompetitorSelectorSheet> createState() =>
      _CompetitorSelectorSheetState();
}

class _CompetitorSelectorSheetState
    extends ConsumerState<CompetitorSelectorSheet> {
  late List<String> _tempSelectedIds;

  @override
  void initState() {
    super.initState();
    _tempSelectedIds = List<String>.from(widget.initialSelectedIds);
  }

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
    final competitorsAsync = ref.watch(competitorSelectionProvider);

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
                : () => widget.onConfirm(_tempSelectedIds),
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
            onPressed: () => ref.invalidate(competitorSelectionProvider),
            variant: AeroButtonVariant.outline,
          ),
        ),
        data: (competitors) {
          if (competitors.isEmpty) {
            return const AeroEmptyState(
              icon: Icons.people_outline,
              title: 'No hay competidores disponibles',
              message: 'Crea un competidor primero',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: competitors.length,
            itemBuilder: (context, index) {
              final comp = competitors[index];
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
