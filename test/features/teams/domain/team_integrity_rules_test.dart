// test/features/teams/domain/team_integrity_rules_test.dart
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';
import 'package:aero_score_app/src/features/teams/domain/'
    'team_integrity_rules.dart';
import 'package:flutter_test/flutter_test.dart';

TeamEntity _team(
  String id, {
  List<String> members = const <String>[],
  String? coach = 'c1',
}) => TeamEntity(
  id: id,
  name: 'T$id',
  university: 'UCI',
  email: 't$id@uci.cu',
  faculty: 'FIO',
  coachId: coach,
  competitorIds: members,
);

/// Punto de entrada de la suite de reglas de integridad de roster.
void main() {
  group('rosterDuplicates (R-EQ-1)', () {
    test('sin solapamiento no reporta nada', () {
      final teams = <TeamEntity>[
        _team('a', members: <String>['m1', 'm2']),
        _team('b', members: <String>['m3']),
      ];
      expect(rosterDuplicates(teams), isEmpty);
    });

    test('un miembro en dos rosters se reporta una sola vez', () {
      final teams = <TeamEntity>[
        _team('a', members: <String>['m1', 'm2']),
        _team('b', members: <String>['m2', 'm3']),
      ];
      expect(rosterDuplicates(teams), <String>['m2']);
    });
  });

  group('coachDuplicates (R-EQ-2)', () {
    test('entrenadores distintos no reportan', () {
      final teams = <TeamEntity>[_team('a'), _team('b', coach: 'c2')];
      expect(coachDuplicates(teams), isEmpty);
    });

    test('el mismo entrenador en dos equipos se reporta', () {
      final teams = <TeamEntity>[_team('a'), _team('b')];
      expect(coachDuplicates(teams), <String>['c1']);
    });

    test('equipos sin entrenador no cuentan', () {
      final teams = <TeamEntity>[
        _team('a', coach: null),
        _team('b', coach: null),
      ];
      expect(coachDuplicates(teams), isEmpty);
    });
  });

  group('teamCompositionError (R-EQ-4)', () {
    test('roster de dos o mas es componible', () {
      expect(
        teamCompositionError(_team('a', members: <String>['m1', 'm2'])),
        isNull,
      );
    });

    test('roster de uno o de cero devuelve error', () {
      expect(
        teamCompositionError(_team('a', members: <String>['m1'])),
        isNotNull,
      );
      expect(teamCompositionError(_team('a')), isNotNull);
    });
  });

  group('rosterOrphans y rosterInactiveMembers', () {
    test('huerfanos e inactivos se separan de los miembros sanos', () {
      final team = _team('a', members: <String>['m1', 'm2', 'm3']);
      final members = <String, RosterMember>{
        'm1': (id: 'm1', active: true),
        'm2': (id: 'm2', active: false),
      };
      expect(rosterOrphans(team, members), <String>['m3']);
      expect(rosterInactiveMembers(team, members), <String>['m2']);
    });
  });
}
