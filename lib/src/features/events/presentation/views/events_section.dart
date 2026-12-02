// lib/src/features/events/presentation/views/events_section.dart
import 'dart:async';

import 'package:aero_score_app/src/features/events/data/di/event_providers.dart';
import 'package:aero_score_app/src/features/events/presentation/providers/'
    'event_form_state.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/'
    'event_form.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/'
    'event_list_view.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_alert_dialog.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_section_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sección del panel que alterna entre la lista de eventos y el formulario.
///
/// El borrado se confirma con el diálogo del catálogo y avisa con la pieza
/// de aviso del catálogo. La devolución de éxito del formulario ya no
/// emite un mensajero crudo de Material: solo limpia estado e invalida la
/// lista, porque el aviso de guardado pertenece a una sola fuente.
///
/// Hallazgo registrado para el residual: la devolución de éxito parece no
/// invocarse nunca desde el formulario de evento, así que su cableado es
/// deuda de estado y se verifica aparte, sin parchearlo aquí.
class EventsSection extends ConsumerWidget {
  /// Crea la sección de eventos.
  const EventsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(eventFormProvider);
    final showForm = formState.mode != FormMode.idle;

    if (showForm) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: AeroEventForm(
          initialEvent: formState.draft,
          onSuccess: () {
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
