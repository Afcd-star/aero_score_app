import 'package:aero_score_app/src/core/error/failures.dart';
import 'package:aero_score_app/src/features/teams/data/repositories/'
    'team_repository_impl.dart';
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocketbase/pocketbase.dart';

class _MockPocketBase extends Mock implements PocketBase {}

class _MockRecordService extends Mock implements RecordService {}

class _RepositoryHarness {
  _RepositoryHarness() {
    repository = TeamRepositoryImpl(client);
    when(() => client.collection('teams')).thenReturn(teamRecords);
    when(() => client.collection('competitors')).thenReturn(competitorRecords);
    when(
      () => teamRecords.create(body: any(named: 'body')),
    ).thenAnswer((invocation) async {
      teamWrites.add('create');
      final body = Map<String, dynamic>.from(
        invocation.namedArguments[#body] as Map<String, dynamic>,
      );
      return RecordModel.fromJson(<String, dynamic>{
        ...body,
        'id': 'new-team',
      });
    });
    when(
      () => teamRecords.update(
        any(),
        body: any(named: 'body'),
      ),
    ).thenAnswer((invocation) async {
      teamWrites.add('update');
      final id = invocation.positionalArguments.first as String;
      final body = Map<String, dynamic>.from(
        invocation.namedArguments[#body] as Map<String, dynamic>,
      );
      return RecordModel.fromJson(<String, dynamic>{...body, 'id': id});
    });
    when(
      () => competitorRecords.update(
        any(),
        body: any(named: 'body'),
      ),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      final body = Map<String, dynamic>.from(
        invocation.namedArguments[#body] as Map<String, dynamic>,
      );
      competitorUpdates.add((id: id, body: body));
      if (failingCompetitorId == id) {
        throw Exception('error de proyección');
      }
      return RecordModel.fromJson(<String, dynamic>{...body, 'id': id});
    });
  }

  final client = _MockPocketBase();
  final teamRecords = _MockRecordService();
  final competitorRecords = _MockRecordService();
  late final TeamRepositoryImpl repository;
  final teamWrites = <String>[];
  final competitorUpdates = <({String id, Map<String, dynamic> body})>[];
  final requestedPages = <int>[];
  final readCompetitorIds = <String>[];
  String? failingCompetitorId;

  void stubTeamPages(
    Map<int, List<RecordModel>> pages, {
    required int totalPages,
  }) {
    when(
      () => teamRecords.getList(
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
        expand: any(named: 'expand'),
      ),
    ).thenAnswer((invocation) async {
      final page = invocation.namedArguments[#page] as int;
      requestedPages.add(page);
      final items = pages[page] ?? const <RecordModel>[];
      return ResultList<RecordModel>(
        page: page,
        perPage: 500,
        totalItems: items.length,
        totalPages: totalPages,
        items: items,
      );
    });
  }

  void stubCompetitorRecords(Map<String, Map<String, dynamic>> records) {
    when(
      () => competitorRecords.getOne(
        any(),
        fields: any(named: 'fields'),
      ),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      readCompetitorIds.add(id);
      return RecordModel.fromJson(records[id] ?? <String, dynamic>{'id': id});
    });
  }
}

TeamEntity _team(
  String id, {
  String name = 'Estrellas Acrobáticas',
  String coachId = 'coach-1',
  List<String> competitorIds = const <String>['member-1', 'member-2'],
}) {
  return TeamEntity(
    id: id,
    name: name,
    university: 'Universidad Central',
    faculty: 'FIO',
    coachId: coachId,
    email: '$id@example.com',
    competitorIds: competitorIds,
  );
}

RecordModel _teamRecord(TeamEntity team) {
  return RecordModel.fromJson(<String, dynamic>{
    'id': team.id,
    'name': team.name,
    'university': team.university,
    'faculty': team.faculty,
    'coachId': team.coachId,
    'email': team.email,
    'status': team.status,
    'competitorIds': team.competitorIds,
  });
}

void main() {
  late _RepositoryHarness harness;

  setUp(() {
    harness = _RepositoryHarness();
  });

  group('TeamRepositoryImpl roster integrity', () {
    test('creation projects each new roster member', () async {
      harness.stubTeamPages(const <int, List<RecordModel>>{
        1: [],
      }, totalPages: 1);
      final team = _team(
        'new-team',
        competitorIds: const <String>['member-a', 'member-b'],
      );

      final result = await harness.repository.createTeam(team);

      expect(result.isRight, isTrue);
      expect(harness.teamWrites, <String>['create']);
      expect(
        harness.competitorUpdates.map((update) => update.id),
        <String>['member-a', 'member-b'],
      );
      expect(harness.competitorUpdates[0].body, <String, dynamic>{
        'teamId': 'new-team',
        'teamName': team.name,
      });
      expect(harness.competitorUpdates[1].body, <String, dynamic>{
        'teamId': 'new-team',
        'teamName': team.name,
      });
    });

    test(
      'update repairs additions, drifted retained member and removals',
      () async {
        final oldTeam = _team(
          'team-1',
          name: 'Nombre anterior',
          competitorIds: const <String>[
            'retained-drift',
            'retained-current',
            'removed',
          ],
        );
        harness
          ..stubTeamPages(
            <int, List<RecordModel>>{
              1: <RecordModel>[_teamRecord(oldTeam)],
            },
            totalPages: 1,
          )
          ..stubCompetitorRecords(<String, Map<String, dynamic>>{
            'retained-drift': <String, dynamic>{
              'id': 'retained-drift',
              'teamId': 'stale-team',
              'teamName': 'Nombre anterior',
            },
            'retained-current': <String, dynamic>{
              'id': 'retained-current',
              'teamId': 'team-1',
              'teamName': 'Nuevo nombre',
            },
          });
        final updatedTeam = _team(
          'team-1',
          name: 'Nuevo nombre',
          competitorIds: const <String>[
            'added',
            'retained-drift',
            'retained-current',
          ],
        );

        final result = await harness.repository.updateTeam(updatedTeam);

        expect(result.isRight, isTrue);
        expect(harness.teamWrites, <String>['update']);
        expect(
          harness.readCompetitorIds,
          <String>['retained-drift', 'retained-current'],
        );
        expect(
          harness.competitorUpdates.map((update) => update.id),
          <String>['added', 'retained-drift', 'removed'],
        );
        expect(harness.competitorUpdates[0].body, <String, dynamic>{
          'teamId': 'team-1',
          'teamName': 'Nuevo nombre',
        });
        expect(harness.competitorUpdates[1].body, <String, dynamic>{
          'teamId': 'team-1',
          'teamName': 'Nuevo nombre',
        });
        expect(harness.competitorUpdates[2].body, <String, dynamic>{
          'teamId': '',
          'teamName': '',
        });
      },
    );

    test('duplicate roster member rejects create without writes', () async {
      harness.stubTeamPages(
        <int, List<RecordModel>>{
          1: <RecordModel>[
            _teamRecord(
              _team('other-team', competitorIds: const <String>['shared', 'x']),
            ),
          ],
        },
        totalPages: 1,
      );

      final result = await harness.repository.createTeam(
        _team('new-team', competitorIds: const <String>['shared', 'y']),
      );

      expect(result.isLeft, isTrue);
      expect(result.left, isA<ValidationFailure>());
      expect(harness.teamWrites, isEmpty);
      expect(harness.competitorUpdates, isEmpty);
    });

    test('duplicate coach rejects create without writes', () async {
      harness.stubTeamPages(
        <int, List<RecordModel>>{
          1: <RecordModel>[
            _teamRecord(
              _team(
                'other-team',
                coachId: 'shared-coach',
                competitorIds: const <String>['other-a', 'other-b'],
              ),
            ),
          ],
        },
        totalPages: 1,
      );

      final result = await harness.repository.createTeam(
        _team(
          'new-team',
          coachId: 'shared-coach',
          competitorIds: const <String>['new-a', 'new-b'],
        ),
      );

      expect(result.isLeft, isTrue);
      expect(result.left, isA<ValidationFailure>());
      expect(harness.teamWrites, isEmpty);
      expect(harness.competitorUpdates, isEmpty);
    });

    test(
      'duplicate found on a later page rejects create without writes',
      () async {
        harness.stubTeamPages(
          <int, List<RecordModel>>{
            1: <RecordModel>[
              _teamRecord(
                _team(
                  'first-team',
                  coachId: 'coach-2',
                  competitorIds: const <String>['first-a', 'first-b'],
                ),
              ),
            ],
            2: <RecordModel>[
              _teamRecord(
                _team(
                  'second-team',
                  coachId: 'coach-3',
                  competitorIds: const <String>['shared', 'second-b'],
                ),
              ),
            ],
          },
          totalPages: 2,
        );

        final result = await harness.repository.createTeam(
          _team(
            'new-team',
            competitorIds: const <String>['shared', 'new-b'],
          ),
        );

        expect(result.isLeft, isTrue);
        expect(result.left, isA<ValidationFailure>());
        expect(harness.requestedPages, <int>[1, 2]);
        expect(harness.teamWrites, isEmpty);
      },
    );

    test('failure loading rosters rejects create without writes', () async {
      when(
        () => harness.teamRecords.getList(
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
          expand: any(named: 'expand'),
        ),
      ).thenThrow(Exception('fallo de lectura'));

      final result = await harness.repository.createTeam(_team('new-team'));

      expect(result.isLeft, isTrue);
      expect(result.left, isA<ServerFailure>());
      expect(harness.teamWrites, isEmpty);
      expect(harness.competitorUpdates, isEmpty);
    });

    test(
      'projection failure preserves team save and processes later members',
      () async {
        harness
          ..stubTeamPages(const <int, List<RecordModel>>{
            1: [],
          }, totalPages: 1)
          ..failingCompetitorId = 'member-a';

        final result = await harness.repository.createTeam(
          _team(
            'new-team',
            competitorIds: const <String>['member-a', 'member-b'],
          ),
        );

        expect(result.isRight, isTrue);
        expect(harness.teamWrites, <String>['create']);
        expect(
          harness.competitorUpdates.map((update) => update.id),
          <String>['member-a', 'member-b'],
        );
      },
    );
  });
}
