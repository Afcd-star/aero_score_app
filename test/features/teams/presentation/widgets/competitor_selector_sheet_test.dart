// test/features/teams/presentation/widgets/competitor_selector_sheet_test.dart
import 'package:aero_score_app/src/features/auth/presentation/providers/'
    'coach_provider.dart';
import 'package:aero_score_app/src/features/competitors/presentation/'
    'providers/competitor_selector_provider.dart';
import 'package:aero_score_app/src/features/teams/data/di/teams_providers.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/team_entity.dart';
import 'package:aero_score_app/src/features/teams/presentation/providers/'
    'roster_availability_provider.dart';
import 'package:aero_score_app/src/features/teams/presentation/widgets/'
    'competitor_selector_sheet.dart';
import 'package:aero_score_app/src/features/teams/presentation/widgets/'
    'team_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

CompetitorSelectionInfo _competitor(String id, String firstName) {
  return CompetitorSelectionInfo(
    id: id,
    firstName: firstName,
    lastName: 'Competidor',
    nationalId: '12345678901',
    university: 'Universidad',
  );
}

Future<void> _pumpSelector(
  WidgetTester tester, {
  required String? currentTeamId,
  required List<String> alreadyInRosterIds,
  required List<CompetitorSelectionInfo> availableCompetitors,
  required void Function(List<String>) onConfirm,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        rosterAvailabilityProvider.overrideWith(
          (ref, _) async => availableCompetitors,
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: CompetitorSelectorSheet(
            alreadyInRosterIds: alreadyInRosterIds,
            currentTeamId: currentTeamId,
            onConfirm: onConfirm,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('CompetitorSelectorSheet', () {
    testWidgets('excludes current roster members and confirms only additions', (
      tester,
    ) async {
      List<String>? confirmedIds;
      final existing = _competitor('existing', 'Miembro');
      final available = _competitor('available', 'Nuevo');

      await _pumpSelector(
        tester,
        currentTeamId: 'team-1',
        alreadyInRosterIds: const <String>['existing'],
        availableCompetitors: <CompetitorSelectionInfo>[existing, available],
        onConfirm: (ids) => confirmedIds = ids,
      );

      expect(find.text('Miembro Competidor'), findsNothing);
      expect(find.text('Nuevo Competidor'), findsOneWidget);
      expect(find.text('0 seleccionado(s)'), findsOneWidget);

      await tester.tap(find.text('Nuevo Competidor'));
      await tester.pump();
      await tester.tap(find.text('Confirmar'));
      await tester.pump();

      expect(confirmedIds, <String>['available']);
    });

    testWidgets('shows contextual message when creating without candidates', (
      tester,
    ) async {
      await _pumpSelector(
        tester,
        currentTeamId: null,
        alreadyInRosterIds: const <String>[],
        availableCompetitors: const <CompetitorSelectionInfo>[],
        onConfirm: (_) {},
      );

      expect(
        find.text(
          'No hay competidores libres; crea uno o libera uno '
          'de otro equipo',
        ),
        findsOneWidget,
      );
    });

    testWidgets('explains that existing roster members are managed in form', (
      tester,
    ) async {
      await _pumpSelector(
        tester,
        currentTeamId: 'team-1',
        alreadyInRosterIds: const <String>['existing'],
        availableCompetitors: <CompetitorSelectionInfo>[
          _competitor('existing', 'Miembro'),
        ],
        onConfirm: (_) {},
      );

      expect(
        find.text(
          'No hay competidores adicionales disponibles. '
          'Los miembros actuales se gestionan desde el roster del formulario.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('form keeps existing chips and adds confirmed candidates', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 1400);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final existing = _competitor('existing', 'Miembro');
      final available = _competitor('available', 'Nuevo');
      const team = TeamEntity(
        id: 'team-1',
        name: 'Equipo',
        university: 'Universidad',
        email: 'equipo@example.com',
        faculty: 'FIO',
        coachId: 'coach-1',
        competitorIds: <String>['existing'],
      );
      final container = ProviderContainer(
        overrides: [
          coachesProvider.overrideWith((ref) async => const <CoachInfo>[]),
          competitorSelectionProvider.overrideWith(
            (ref) async => <CompetitorSelectionInfo>[existing, available],
          ),
          rosterAvailabilityProvider.overrideWith(
            (ref, _) async => <CompetitorSelectionInfo>[existing, available],
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(teamFormProvider.notifier).prepareForEdit(team);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: AeroTeamForm(initialTeam: team),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Agregar Competidores'));
      await tester.tap(find.text('Agregar Competidores'));
      await tester.pumpAndSettle();

      final selector = find.byType(CompetitorSelectorSheet);
      expect(
        find.descendant(
          of: selector,
          matching: find.text('Miembro Competidor'),
        ),
        findsNothing,
      );
      await tester.tap(
        find.descendant(
          of: selector,
          matching: find.text('Nuevo Competidor'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(find.text('2 seleccionados'), findsOneWidget);
      expect(find.text('Miembro Competidor'), findsOneWidget);
      expect(find.text('Nuevo Competidor'), findsOneWidget);
    });
  });
}
