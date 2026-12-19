// lib/src/features/teams/presentation/providers/roster_availability_provider.dart
import 'package:aero_score_app/src/features/competitors/presentation/'
    'providers/competitor_selector_provider.dart';
import 'package:aero_score_app/src/features/teams/data/di/'
    'teams_providers.dart';
import 'package:aero_score_app/src/features/teams/domain/'
    'team_integrity_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Competidores activos disponibles para el roster de un equipo, derivados
/// de autoridad (teams.competitorIds) y no de la proyeccion teamId.
///
/// La clave del family es el identificador del equipo en edicion, o nulo
/// cuando se crea uno nuevo. Los miembros del equipo en edicion siguen
/// disponibles para si mismos porque su roster es el que se edita;
/// cualquier otro roster los ocupa. La proyeccion teamId no se consulta,
/// que es el dato que se pudria con dos escrituras independientes.
///
/// El universo de candidatos ya viene filtrado por estado activo en el
/// servidor desde competitorSelectionProvider, asi que esta pieza solo
/// cruza con autoridad: devuelve exactamente los disponibles, nunca la
/// lista completa, y un fallo de carga de equipos se propaga como error
/// de la AsyncValue en vez de degradar a lista vacia, porque una lista
/// vacia mentiria diciendo que no hay miembros cuando no sabemos que
/// rosters estan ocupados.
///
/// El ignore del lint es deliberado y acotado: en esta version de Riverpod
/// el typedef de la familia no se exporta por la API publica, asi que
/// anotar el tipo no compila. Se revisitara al adoptar riverpod_generator.
// ignore: specify_nonobvious_property_types
final rosterAvailabilityProvider = FutureProvider.family
    .autoDispose<List<CompetitorSelectionInfo>, String?>(
      (ref, editingTeamId) async {
        final active = await ref.watch(competitorSelectionProvider.future);
        final teamsResult = await ref
            .watch(teamRepositoryProvider)
            .getAll(perPage: 500);
        final teams = teamsResult.fold(
          (failure) => Error.throwWithStackTrace(
            StateError(
              'No se pudo cargar los equipos para derivar disponibilidad: '
              '${failure.message}',
            ),
            StackTrace.current,
          ),
          (t) => t,
        );
        final avail = availableIdsByAuthority(
          candidateIds: active.map((c) => c.id),
          teams: teams,
          editingTeamId: editingTeamId,
        );
        return active.where((c) => avail.contains(c.id)).toList();
      },
    );
