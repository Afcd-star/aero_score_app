// lib/src/features/events/presentation/widgets/event_list_view.dart
import 'dart:async';

import 'package:aero_score_app/src/core/theme/app_colors.dart';
import 'package:aero_score_app/src/core/theme/text_styles.dart';
import 'package:aero_score_app/src/features/events/domain/entities/'
    'event_entity.dart';
import 'package:aero_score_app/src/features/events/presentation/providers/'
    'event_filter_provider.dart';
import 'package:aero_score_app/src/features/events/presentation/widgets/'
    'event_status_badge.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_badge.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_button.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_card.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_collapsible.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_empty_state.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_filter_bar.dart';
import 'package:aero_score_app/src/shared/presentation/widgets/aero/'
    'aero_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Etiquetas del filtro de estado, en su orden de aparición.
const List<String> _statusLabels = <String>[
  'Todos',
  'Próximos',
  'En curso',
  'Finalizados',
];

/// Valores de estado por posición del filtro.
const List<String> _statusValues = <String>[
  'all',
  'Planificado',
  'En curso',
  'Finalizado',
];

/// Etiquetas del filtro de fecha, con la ausencia de filtro al frente.
const List<String> _dateLabels = <String>[
  'Todas',
  'Hoy',
  'Esta semana',
  'Este mes',
  'Personalizado',
];

/// Lectura del estado de expansión del filtro de fecha.
final isDateFilterExpandedProvider = Provider<bool>((ref) {
  return ref.watch(_isDateFilterExpandedStateProvider);
});

final _isDateFilterExpandedStateProvider =
    NotifierProvider<DateFilterNotifier, bool>(DateFilterNotifier.new);

/// Notificador del pliegue del filtro de fecha.
class DateFilterNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// Alterna el pliegue.
  void toggleExpanded() => state = !state;

  /// Despliega el filtro.
  void expand() => state = true;
}

/// Lista de eventos con filtros de estado y fecha, y acciones por evento.
///
/// Deuda de pertenencia declarada: el archivo vive bajo admin pero consume
/// entidades de eventos, y su reubicación va en el frente de pertenencia.
class EventListView extends ConsumerWidget {
  /// Crea la lista con la acción de crear y las de editar y eliminar.
  const EventListView({
    required this.onAddEvent,
    super.key,
    this.onEdit,
    this.onDelete,
  });

  /// Acción que abre la creación de un evento.
  final VoidCallback onAddEvent;

  /// Acción que abre la edición del evento indicado.
  final void Function(EventEntity)? onEdit;

  /// Acción que solicita el borrado del identificador dado.
  final void Function(String)? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredEventsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.getGlowGradient(),
                borderRadius: BorderRadius.circular(24),
              ),
              // Primitiva legítima: el icono vive sobre el degradado de
              // marca, que no sigue el brillo.
              child: const Icon(Icons.event, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Eventos',
                    style: AppTextStyles.baseTextTheme.titleLarge,
                  ),
                  filteredAsync.when(
                    data: (list) => Text(
                      'Gestión y seguimiento de eventos '
                      '(${list.length} registrado'
                      '${list.length == 1 ? '' : 's'})',
                      style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatusFilterBar(ref),
        const SizedBox(height: 12),
        _buildDateFilterBar(ref, context),
        const SizedBox(height: 16),
        AeroButton(
          label: 'Crear Nuevo Evento',
          onPressed: onAddEvent,
          icon: const Icon(Icons.add, size: 20),
          gradient: AppColors.getGlowGradient(),
          fullWidth: true,
        ),
        const SizedBox(height: 24),
        filteredAsync.when(
          loading: _buildSkeleton,
          error: (error, _) => _buildErrorState(context, error.toString()),
          data: (events) => events.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: events.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) => _buildEventCard(
                    context,
                    events[index],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStatusFilterBar(WidgetRef ref) {
    final filter = ref.watch(eventFilterProvider);
    final i = _statusValues.indexOf(filter.status);
    return AeroFilterBar(
      label: 'Estado',
      options: _statusLabels,
      selectedIndex: i < 0 ? 0 : i,
      onChanged: (index) => ref
          .read(eventFilterProvider.notifier)
          .updateStatus(_statusValues[index]),
    );
  }

  Widget _buildDateFilterBar(WidgetRef ref, BuildContext context) {
    final isExpanded = ref.watch(isDateFilterExpandedProvider);
    final filter = ref.watch(eventFilterProvider);

    return AeroCollapsible(
      expanded: isExpanded,
      onToggle: () => ref
          .read(_isDateFilterExpandedStateProvider.notifier)
          .toggleExpanded(),
      header: Text('Fecha', style: AppTextStyles.baseTextTheme.labelMedium),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          AeroFilterBar(
            options: _dateLabels,
            selectedIndex: _dateIndex(filter.dateRange),
            onChanged: (i) => _onDateOption(context, ref, i),
          ),
          if (filter.dateRange != null) ...[
            const SizedBox(height: 8),
            _buildSelectedRange(context, filter.dateRange!),
          ],
        ],
      ),
    );
  }

  /// Índice del rango activo. Cero es el estado sin filtro, alcanzable
  /// tocando la primera ficha, y cuatro es un rango fuera de preajustes.
  int _dateIndex(DateTimeRange? range) {
    if (range == null) {
      return 0;
    }
    if (_sameRange(range, _getTodayRange())) {
      return 1;
    }
    if (_sameRange(range, _getWeekRange())) {
      return 2;
    }
    if (_sameRange(range, _getMonthRange())) {
      return 3;
    }
    return 4;
  }

  bool _sameRange(DateTimeRange a, DateTimeRange b) =>
      a.start == b.start && a.end == b.end;

  void _onDateOption(BuildContext context, WidgetRef ref, int index) {
    final notifier = ref.read(eventFilterProvider.notifier);
    switch (index) {
      case 0:
        notifier.clearDateFilter();
      case 1:
        notifier.updateDateRange(_getTodayRange());
      case 2:
        notifier.updateDateRange(_getWeekRange());
      case 3:
        notifier.updateDateRange(_getMonthRange());
      case 4:
        unawaited(_showCustomRangePicker(context, ref));
    }
  }

  Widget _buildSelectedRange(BuildContext context, DateTimeRange range) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.date_range, size: 14, color: AppColors.fuchsia),
          const SizedBox(width: 4),
          Text(
            '${_formatDate(range.start)} a ${_formatDate(range.end)}',
            style: AppTextStyles.baseTextTheme.bodySmall?.copyWith(
              color: AppColors.fuchsia,
            ),
          ),
        ],
      ),
    );
  }

  /// Abre el selector de rango y guarda la elección.
  ///
  /// Deuda declarada: el selector de rango es pieza de Material sin
  /// equivalente en el catálogo.
  Future<void> _showCustomRangePicker(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final filter = ref.read(eventFilterProvider);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDateRange: filter.dateRange,
      locale: const Locale('es', 'ES'),
    );
    if (picked != null) {
      ref.read(eventFilterProvider.notifier).updateDateRange(picked);
      ref.read(_isDateFilterExpandedStateProvider.notifier).expand();
    }
  }

  DateTimeRange _getTodayRange() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start
        .add(const Duration(days: 1))
        .subtract(const Duration(seconds: 1));
    return DateTimeRange(start: start, end: end);
  }

  DateTimeRange _getWeekRange() {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    final weekStart = DateTime(start.year, start.month, start.day);
    final weekEnd = weekStart
        .add(const Duration(days: 7))
        .subtract(const Duration(seconds: 1));
    return DateTimeRange(start: weekStart, end: weekEnd);
  }

  DateTimeRange _getMonthRange() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return DateTimeRange(start: start, end: end);
  }

  String _formatDate(DateTime date) =>
      DateFormat('d MMM', 'es_ES').format(date);

  Widget _buildSkeleton() {
    return Column(
      children: List.generate(
        3,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: AeroSkeleton(height: 220),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const AeroEmptyState(
      icon: Icons.event_outlined,
      title: 'No hay eventos en esta categoría',
      message: 'Crea tu primer evento para comenzar.',
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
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
              'Error al cargar eventos: $error',
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventEntity event) {
    final scheme = Theme.of(context).colorScheme;
    final id = event.id;

    return AeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EventStatusBadge(status: event.status, size: BadgeSize.small),
              const SizedBox(width: 8),
              AeroBadge(
                label: event.category.value,
                variant: BadgeVariant.info,
                size: BadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            event.name,
            style: AppTextStyles.baseTextTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            context,
            Icons.calendar_today,
            _formatDateFull(event.date),
          ),
          if (event.time != null && event.time!.isNotEmpty)
            _buildDetailRow(
              context,
              Icons.access_time,
              _formatTime(event.time!),
            ),
          _buildDetailRow(context, Icons.category, event.category.value),
          if (event.location.isNotEmpty)
            _buildDetailRow(context, Icons.location_on, event.location),
          if (event.teamIds.isNotEmpty)
            _buildDetailRow(
              context,
              Icons.people,
              '${event.teamIds.length} equipos participante'
              '${event.teamIds.length == 1 ? '' : 's'}',
            ),
          const SizedBox(height: 16),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AeroButton(
                  label: 'Editar',
                  onPressed: onEdit != null ? () => onEdit!(event) : null,
                  icon: const Icon(Icons.edit, size: 18),
                  gradient: AppColors.getGlowGradient(),
                ),
              ),
              const SizedBox(width: 12),
              AeroButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                iconOnly: true,
                variant: AeroButtonVariant.destructive,
                onPressed: onDelete != null && id != null
                    ? () => onDelete!(id)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.fuchsia),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.baseTextTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateFull(DateTime date) =>
      DateFormat("EEEE, d 'de' MMMM 'de' yyyy", 'es_ES').format(date);

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    } on FormatException {
      return time;
    }
  }
}
