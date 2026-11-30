// test/features/events/presentation/providers/event_filter_provider_test.dart
import 'package:aero_score_app/src/features/events/presentation/'
    'providers/event_filter_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rango = DateTimeRange(
    start: DateTime(2026),
    end: DateTime(2026, 1, 7),
  );

  test('updateDateRange fija el rango y clearDateFilter lo retira', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(eventFilterProvider.notifier)
      ..updateDateRange(rango);
    expect(container.read(eventFilterProvider).dateRange, rango);

    notifier.clearDateFilter();
    expect(container.read(eventFilterProvider).dateRange, isNull);
    expect(container.read(eventFilterProvider).status, 'all');
  });

  test('clearAllFilters retira rango y estado a la vez', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(eventFilterProvider.notifier)
      ..updateStatus('Finalizado')
      ..updateDateRange(rango)
      ..clearAllFilters();

    final filtro = container.read(eventFilterProvider);
    expect(filtro.dateRange, isNull);
    expect(filtro.status, 'all');
  });
}
