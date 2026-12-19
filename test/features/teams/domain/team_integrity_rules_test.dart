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
  group('rosterMembershipDiff', () {
    test('rosters iguales no producen cambios', () {
      final diff = rosterMembershipDiff(
        <String>['m1', 'm2'],
        <String>['m1', 'm2'],
      );

      expect(diff.added, isEmpty);
      expect(diff.removed, isEmpty);
    });

    test('solo altas conservan el orden y eliminan duplicados', () {
      final diff = rosterMembershipDiff(
        <String>['m1'],
        <String>['m1', 'm3', 'm2', 'm3'],
      );

      expect(diff.added, <String>['m3', 'm2']);
      expect(diff.removed, isEmpty);
    });

    test('solo bajas conservan el orden y eliminan duplicados', () {
      final diff = rosterMembershipDiff(
        <String>['m1', 'm4', 'm2', 'm4'],
        <String>['m1'],
      );

      expect(diff.added, isEmpty);
      expect(diff.removed, <String>['m4', 'm2']);
    });

    test('cambio mixto conserva el orden de cada roster', () {
      final diff = rosterMembershipDiff(
        <String>['m4', 'm1', 'm3'],
        <String>['m5', 'm1', 'm2'],
      );

      expect(diff.added, <String>['m5', 'm2']);
      expect(diff.removed, <String>['m4', 'm3']);
    });
  });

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

  group('availableIdsByAuthority (disponibilidad por autoridad)', () {
    final teams = <TeamEntity>[
      _team('a', members: <String>['m1', 'm2']),
      _team('b', members: <String>['m3']),
    ];

    test('un id en roster de otro equipo no esta disponible', () {
      final avail = availableIdsByAuthority(
        candidateIds: <String>['m1', 'm4'],
        teams: teams,
        editingTeamId: 'b',
      );
      expect(avail, <String>{'m4'});
    });

    test('un id en roster del equipo en edicion sigue disponible', () {
      final avail = availableIdsByAuthority(
        candidateIds: <String>['m3', 'm4'],
        teams: teams,
        editingTeamId: 'b',
      );
      expect(avail, <String>{'m3', 'm4'});
    });

    test('con editingTeamId nulo cualquier id en cualquier roster ocupa', () {
      final avail = availableIdsByAuthority(
        candidateIds: <String>['m1', 'm3', 'm4'],
        teams: teams,
        editingTeamId: null,
      );
      expect(avail, <String>{'m4'});
    });

    test('un id duplicado en dos rosters no se ofrece como disponible', () {
      final sucio = <TeamEntity>[
        _team('a', members: <String>['m1']),
        _team('b', members: <String>['m1']),
      ];
      final avail = availableIdsByAuthority(
        candidateIds: <String>['m1', 'm2'],
        teams: sucio,
        editingTeamId: null,
      );
      expect(avail, <String>{'m2'});
    });

    test('sin rosters todos los candidatos estan disponibles', () {
      final avail = availableIdsByAuthority(
        candidateIds: <String>['m1', 'm2'],
        teams: <TeamEntity>[],
        editingTeamId: null,
      );
      expect(avail, <String>{'m1', 'm2'});
    });
  });
}
