// test/features/admin/domain/admin_section_test.dart
import 'package:aero_score_app/src/features/admin/domain/admin_section_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// Punto de entrada de la suite de secciones.
void main() {
  group('AdminSection', () {
    test('el catalogo tiene las seis secciones del panel', () {
      expect(AdminSectionCatalog.values.length, 7);
    });

    test('pathName coincide con el nombre del enum', () {
      for (final seccion in AdminSectionCatalog.values) {
        expect(seccion.pathName, seccion.name);
      }
    });

    test('cada seccion tiene su etiqueta en espanol', () {
      const <AdminSectionCatalog, String>{
        AdminSectionCatalog.home: 'Inicio',
        AdminSectionCatalog.teams: 'Equipos',
        AdminSectionCatalog.events: 'Eventos',
        AdminSectionCatalog.competitors: 'Competidores',
        AdminSectionCatalog.users: 'Usuarios',
        AdminSectionCatalog.rules: 'Reglamento',
        AdminSectionCatalog.settings: 'Configuración',
      }.forEach((seccion, etiqueta) {
        expect(seccion.label, etiqueta);
      });
    });
  });
}
