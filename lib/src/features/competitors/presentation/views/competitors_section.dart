// lib/src/features/competitors/presentation/views/competitors_section.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/'
    'competitors/data/di/competitors_providers.dart';
import 'package:aero_score_app/src/features/'
    'competitors/domain/entities/competitor_entity.dart';
import 'package:aero_score_app/src/features/'
    'competitors/presentation/widgets/competitor_form.dart';
import 'package:aero_score_app/src/features/'
    'competitors/presentation/widgets/competitor_list_view.dart';
import 'package:aero_score_app/src/shared/'
    'presentation/widgets/aero/aero_alert_dialog.dart';
import 'package:aero_score_app/src/shared/'
    'presentation/widgets/aero/aero_button.dart';
import 'package:aero_score_app/src/shared/'
    'presentation/widgets/aero/aero_scroll_to_top.dart';
import 'package:aero_score_app/src/shared/'
    'presentation/widgets/aero/aero_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vista de sección para gestionar competidores.
///
/// Alterna entre la lista y el formulario en línea. El formulario monta
/// su propio botón de volver y gestiona su scroll interno, así que la
/// sección lo devuelve directo, sin envolverlo en otro scroll.
///
/// Los textos del encabezado salen del esquema, no de ternarios de brillo,
/// y el borrado se confirma con el diálogo del catálogo. El aviso de
/// guardado lo emite el formulario, no la sección, para no duplicar la
/// retroalimentación.
class CompetitorsSection extends ConsumerStatefulWidget {
  /// Crea la sección de competidores.
  const CompetitorsSection({super.key});

  @override
  ConsumerState<CompetitorsSection> createState() => _CompetitorsSectionState();
}

class _CompetitorsSectionState extends ConsumerState<CompetitorsSection> {
  bool _showForm = false;
  final ScrollController _listScroll = ScrollController();

  void _openCreate() {
    ref.read(competitorFormProvider.notifier).prepareForCreate();
    setState(() => _showForm = true);
  }

  void _openEdit(CompetitorEntity competitor) {
    ref.read(competitorFormProvider.notifier).prepareForEdit(competitor);
    setState(() => _showForm = true);
  }

  void _onSaved() {
    unawaited(ref.read(competitorListProvider.notifier).refresh());
    ref.read(competitorFormProvider.notifier).clearSuccess();
    setState(() => _showForm = false);
  }

  @override
  void dispose() {
    _listScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showForm) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: CompetitorForm(
          onSuccess: _onSaved,
          onCancel: () => setState(() => _showForm = false),
        ),
      );
    }

    final listState = ref.watch(competitorListProvider);
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        SingleChildScrollView(
          controller: _listScroll,
          padding: const EdgeInsets.all(16),
          child: AeroSectionCard(
            padding: const EdgeInsets.all(24),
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
                        borderRadius: BorderRadius.circular(12),
                      ),
                      // Primitiva legítima: icono blanco sobre degradado
                      // de marca fijo.
                      child: const Icon(
                        Icons.people_outline,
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
                            'Competidores',
                            style: AppTextStyles.baseTextTheme.titleLarge
                                ?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          listState.when(
                            data: (list) => Text(
                              '${list.length} competidor(es) '
                              'registrado(s)',
                              style: AppTextStyles.baseTextTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            loading: () => Text(
                              'Cargando...',
                              style: AppTextStyles.baseTextTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: AeroButton(
                    label: 'Crear Nuevo Competidor',
                    onPressed: _openCreate,
                    icon: const Icon(Icons.add, size: 20),
                    gradient: AppColors.getGlowGradient(),
                  ),
                ),
                const SizedBox(height: 24),
                CompetitorListView(
                  onEdit: _openEdit,
                  onDelete: (id) => _showDeleteConfirmation(context, ref, id),
                ),
              ],
            ),
          ),
        ),
        AeroScrollToTop(controller: _listScroll),
      ],
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) {
    unawaited(
      AeroAlertDialog.show<void>(
        context: context,
        title: 'Eliminar Competidor',
        content: '¿Estás seguro? Esta acción no se puede deshacer.',
        icon: Icons.warning_amber_rounded,
        iconColor: Theme.of(context).colorScheme.error,
        actions: [
          AeroButton(
            label: 'Cancelar',
            variant: AeroButtonVariant.ghost,
            onPressed: () => Navigator.pop(context),
          ),
          AeroButton(
            label: 'Eliminar',
            variant: AeroButtonVariant.destructive,
            onPressed: () {
              unawaited(
                ref.read(competitorListProvider.notifier).deleteCompetitor(id),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
