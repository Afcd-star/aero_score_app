// lib/src/features/events/presentation/views/events_section.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/features/events/data/di/event_providers.dart';
import 'package:aero_score_app/src/features/events/presentation/providers/event_form_state.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/event_form.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/event_list_view.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_alert_dialog.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/aero_section_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EventsSection extends ConsumerWidget {
  const EventsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(eventFormProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showForm = formState.mode != FormMode.idle;

    if (showForm) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: AeroEventForm(
          initialEvent: formState.draft,
          onSuccess: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  formState.isEditing
                      ? 'Evento actualizado ✓'
                      : 'Evento creado ✓',
                ),
                backgroundColor: isDark
                    ? AppColors.successDark
                    : AppColors.successLight,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 3),
              ),
            );
            ref.read(eventFormProvider.notifier).cancelEditing();
            ref.invalidate(eventListProvider);
          },
          onCancel: () => ref.read(eventFormProvider.notifier).cancelEditing(),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: AeroSectionCard(
        child: EventListView(
          onAddEvent: () =>
              ref.read(eventFormProvider.notifier).prepareForCreate(),
          onEdit: (event) =>
              ref.read(eventFormProvider.notifier).prepareForEdit(event),
          onDelete: (id) => unawaited(_confirmDelete(context, ref, id)),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AeroAlertDialog(
        title: 'Eliminar evento',
        content: '¿Estás seguro? Esta acción no se puede deshacer.',
        icon: Icons.warning_amber_rounded,
        actions: <Widget>[
          AeroButton(
            label: 'Cancelar',
            variant: AeroButtonVariant.ghost,
            size: AeroButtonSize.sm,
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          AeroButton(
            label: 'Eliminar',
            variant: AeroButtonVariant.destructive,
            size: AeroButtonSize.sm,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await ref.read(eventListProvider.notifier).deleteEvent(id);
    if (!context.mounted) {
      return;
    }
    AeroToast.success(context, message: 'Evento eliminado.');
  }
}
