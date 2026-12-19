// lib/src/features/competitors/presentation/providers/competitor_selector_provider.dart
import 'package:aero_score_app/src/core/di/dependency_injection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Proyeccion minima de un competidor activo para selectores.
///
/// Vive aqui porque es la proyeccion transversal de competidores y la
/// consumen varias caracteristicas, no solo equipos. El campo teamId es la
/// proyeccion de lectura del equipo que ocupa al competidor, util para
/// mostrar en listas y detalle; NO se usa para decidir disponibilidad,
/// que se deriva de autoridad en el provider de equipos.
class CompetitorSelectionInfo {
  /// Crea la proyeccion con los datos que el selector necesita mostrar.
  const CompetitorSelectionInfo({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.nationalId,
    required this.university,
    this.teamId,
  });

  /// Identificador del competidor asignado por el backend.
  final String id;

  /// Primer nombre del competidor.
  final String firstName;

  /// Apellidos del competidor.
  final String lastName;

  /// Carné de identidad, once dígitos.
  final String nationalId;

  /// Universidad a la que pertenece el competidor.
  final String university;

  /// Identificador del equipo que ocupa al competidor, nulo si esta libre.
  ///
  /// Proyeccion de lectura. La disponibilidad del roster se deriva de
  /// autoridad en el provider de equipos y no de este campo.
  final String? teamId;

  /// Nombre compuesto para listas y etiquetas del selector.
  String get fullName => '$firstName $lastName'.trim();

  /// Dos iniciales sin reventar ante nombres o apellidos vacios.
  String get initials {
    final f = firstName.trim();
    final l = lastName.trim();
    final fi = f.isNotEmpty ? f[0] : '?';
    final li = l.isNotEmpty ? l[0] : '';
    return '$fi$li'.toUpperCase();
  }
}

/// Competidores activos del padron, ordenados por nombre.
///
/// Proyeccion transversal: la consumen equipos para sus chips de roster ya
/// seleccionados y cualquier otro selector de competidor. El limite de 500
/// se alinea con el repositorio; si el padron supera esa cifra hay que
/// paginar el selector, que queda como micro futuro.
final FutureProvider<List<CompetitorSelectionInfo>>
competitorSelectionProvider =
    FutureProvider.autoDispose<List<CompetitorSelectionInfo>>((ref) async {
      final pb = ref.watch(pocketBaseClientProvider);
      final result = await pb
          .collection('competitors')
          .getList(
            page: 1,
            perPage: 500,
            filter: 'status = "active"',
            sort: 'firstName',
          );

      return result.items.map((record) {
        final raw = record.getStringValue('teamId');
        return CompetitorSelectionInfo(
          id: record.id,
          firstName: record.getStringValue('firstName'),
          lastName: record.getStringValue('lastName'),
          nationalId: record.getStringValue('nationalId'),
          university: record.getStringValue('university'),
          teamId: raw.isEmpty ? null : raw,
        );
      }).toList();
    });
