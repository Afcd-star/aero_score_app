// lib/src/features/teams/presentation/widgets/coach_selector_sheet.dart
import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/auth/presentation/providers/'
    'coach_provider.dart';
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

/// Hoja independiente para selección de entrenador.
///
/// Maneja su propio estado de selección única y emite el identificador
/// confirmado al cerrar. Adopta el catálogo con el mismo tratamiento que
/// las otras tres hojas de selección: AeroSheet con encabezado de degradado
/// de la casa, AeroAvatar de dos iniciales, AeroSkeleton durante la carga,
/// AeroEmptyState en vacío y error, y AeroButton en el pie de confirmación.
class CoachSelectorSheet extends ConsumerStatefulWidget {
  /// Crea la hoja con el identificador inicial y la función de confirmación.
  const CoachSelectorSheet({
    required this.initialCoachId,
    required this.onConfirm,
    super.key,
  });

  /// Identificador del entrenador preseleccionado, nulo si no hay.
  final String? initialCoachId;

  /// Función que emite el identificador confirmado al cerrar la hoja.
  final void Function(String?) onConfirm;

  @override
  ConsumerState<CoachSelectorSheet> createState() => _CoachSelectorSheetState();
}

class _CoachSelectorSheetState extends ConsumerState<CoachSelectorSheet> {
  String? _selectedCoachId;

  @override
  void initState() {
    super.initState();
    _selectedCoachId = widget.initialCoachId;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final coachesAsync = ref.watch(coachesProvider);

    return AeroSheet(
      title: 'Seleccionar Entrenador',
      headerGradient: true,
      maxHeight: MediaQuery.of(context).size.height * 0.95,
      onClose: () => Navigator.pop(context),
      actions: [
        Expanded(
          child: Text(
            _selectedCoachId != null
                ? 'Entrenador seleccionado'
                : 'Sin seleccionar',
            style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          width: 160,
          child: AeroButton(
            label: 'Confirmar',
            onPressed: _selectedCoachId == null
                ? null
                : () => widget.onConfirm(_selectedCoachId),
          ),
        ),
      ],
      child: coachesAsync.when(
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
            onPressed: () => ref.invalidate(coachesProvider),
            variant: AeroButtonVariant.outline,
          ),
        ),
        data: (coaches) {
          if (coaches.isEmpty) {
            return const AeroEmptyState(
              icon: Icons.person_outline,
              title: 'No hay entrenadores disponibles',
              message: 'Registra un entrenador primero',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            itemCount: coaches.length,
            itemBuilder: (context, index) {
              final coach = coaches[index];
              final isSelected = _selectedCoachId == coach.id;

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
                    onTap: () => setState(() => _selectedCoachId = coach.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          AeroAvatar(
                            fallbackText: coach.initials.isNotEmpty
                                ? coach.initials
                                : '?',
                            radius: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  coach.displayName,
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
                                  coach.username.isNotEmpty
                                      ? '@${coach.username}'
                                      : 'Sin username',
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
