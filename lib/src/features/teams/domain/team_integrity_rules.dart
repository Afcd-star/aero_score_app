// lib/src/features/teams/domain/team_integrity_rules.dart
import 'package:aero_score_app/src/features/teams/domain/entities/'
    'team_entity.dart';

/// Miembro minimo que las reglas de roster necesitan del competidor.
///
/// Las reglas viven en el dominio de equipos y no importan el dominio de
/// competidores: quien consulta mapea sus entidades a esta proyeccion, y
/// la frontera entre caracteristicas queda intacta.
typedef RosterMember = ({String id, bool active});

/// Calcula los identificadores añadidos y retirados entre dos rosters.
///
/// Compara las listas como conjuntos y devuelve cada identificador una sola
/// vez. `added` conserva el orden de aparicion en [nextIds], mientras que
/// `removed` conserva el orden de aparicion en [previousIds]. Las listas de
/// entrada no se modifican.
({List<String> added, List<String> removed}) rosterMembershipDiff(
  List<String> previousIds,
  List<String> nextIds,
) {
  final previous = previousIds.toSet();
  final next = nextIds.toSet();
  final added = <String>[];
  final seenAdded = <String>{};
  for (final id in nextIds) {
    if (!previous.contains(id) && seenAdded.add(id)) {
      added.add(id);
    }
  }
  final removed = <String>[];
  final seenRemoved = <String>{};
  for (final id in previousIds) {
    if (!next.contains(id) && seenRemoved.add(id)) {
      removed.add(id);
    }
  }
  return (added: added, removed: removed);
}

/// R-EQ-1: identificadores de competidor presentes en mas de un roster.
///
/// La pertenencia es de uno a uno entre competidor y equipo. Un
/// identificador repetido entre rosters rompe la regla aunque cada equipo
/// por separado parezca valido.
List<String> rosterDuplicates(List<TeamEntity> teams) {
  final conteo = <String, int>{};
  for (final team in teams) {
    for (final id in team.competitorIds) {
      conteo[id] = (conteo[id] ?? 0) + 1;
    }
  }
  final dups =
      conteo.entries.where((e) => e.value > 1).map((e) => e.key).toList()
        ..sort();
  return dups;
}

/// R-EQ-2: identificadores de entrenador al frente de mas de un equipo.
///
/// Los equipos sin entrenador no cuentan: la ausencia es permitida por el
/// esquema aunque la validacion de negocio del equipo la exija al guardar.
List<String> coachDuplicates(List<TeamEntity> teams) {
  final conteo = <String, int>{};
  for (final team in teams) {
    final coach = team.coachId;
    if (coach == null || coach.trim().isEmpty) {
      continue;
    }
    conteo[coach] = (conteo[coach] ?? 0) + 1;
  }
  final dups =
      conteo.entries.where((e) => e.value > 1).map((e) => e.key).toList()
        ..sort();
  return dups;
}

/// R-EQ-4: error de composicion de un roster, o nulo si es componible.
///
/// Exige al menos dos competidores. No se aplica al listar ni al cargar:
/// un equipo vacio o de un miembro debe poder verse y repararse, asi que
/// quien llama usa este error solo en el camino de guardado.
String? teamCompositionError(TeamEntity team) {
  if (team.competitorIds.length < TeamEntity.minRosterSize) {
    return 'El equipo debe tener al menos dos competidores';
  }
  return null;
}

/// Identificadores del roster que no corresponden a ningun miembro conocido.
///
/// Es integridad referencial, no regla de negocio: un roster que apunta a
/// un registro inexistente no puede ni mostrarse bien ni sincronizarse.
List<String> rosterOrphans(
  TeamEntity team,
  Map<String, RosterMember> members,
) {
  return team.competitorIds.where((id) => !members.containsKey(id)).toList();
}

/// R-EQ-5: miembros del roster cuyo estado no les permite competir.
///
/// Un competidor inactivo o suspendido no es asignable ni retenible. La
/// regla informa: retirar a una persona de un roster es decision de quien
/// administra, no del validador.
List<String> rosterInactiveMembers(
  TeamEntity team,
  Map<String, RosterMember> members,
) {
  final out = <String>[];
  for (final id in team.competitorIds) {
    final member = members[id];
    if (member != null && !member.active) {
      out.add(id);
    }
  }
  return out;
}

/// Identificadores disponibles para el roster de un equipo, derivados de
/// autoridad y no de proyeccion.
///
/// Disponible significa que el identificador no figura en el roster de
/// ningun equipo, o que figura en el roster del equipo que se edita. La
/// proyeccion teamId del competidor no se consulta: es justamente el dato
/// que se pudre cuando hay dos escrituras independientes para una misma
/// relacion, que fue lo que la auditoria de dos lados destapo.
///
/// Con editingTeamId nulo, que es el caso de creacion, cualquier id que
/// este en cualquier roster queda ocupado. Un id duplicado en dos rosters,
/// que es dato sucio, queda ocupado por al menos uno de ellos y por tanto
/// no se ofrece como disponible: la funcion es defensiva ante datos que
/// aun no fueron limpiados.
Set<String> availableIdsByAuthority({
  required Iterable<String> candidateIds,
  required List<TeamEntity> teams,
  required String? editingTeamId,
}) {
  final occupiedElsewhere = <String>{};
  for (final team in teams) {
    if (editingTeamId != null && team.id == editingTeamId) {
      continue;
    }
    occupiedElsewhere.addAll(team.competitorIds);
  }
  return candidateIds.where((id) => !occupiedElsewhere.contains(id)).toSet();
}
