// lib/src/features/admin/domain/admin_section_catalog.dart

/// Secciones disponibles en el panel de administracion.
///
/// Dominio puro: no importa Flutter. Las etiquetas son cadenas de
/// negocio en espanol; los iconos viven en la extension de
/// presentacion porque IconData si es un tipo de Flutter.
enum AdminSectionCatalog {
  /// Resumen de metricas y actividad.
  home,

  /// Gestion de equipos.
  teams,

  /// Gestion de eventos.
  events,

  /// Gestion de competidores.
  competitors,

  /// Gestion de usuarios, roles y estados de cuenta.
  users,

  /// Consulta del reglamento.
  rules,

  /// Configuracion del panel.
  settings,
}

/// Proyecciones de texto y ruta de las secciones del panel.
extension AdminSectionCatalogX on AdminSectionCatalog {
  /// Segmento de ruta usado por el enrutador.
  String get pathName => name;

  /// Etiqueta visible en espanol.
  String get label => switch (this) {
    AdminSectionCatalog.home => 'Inicio',
    AdminSectionCatalog.teams => 'Equipos',
    AdminSectionCatalog.events => 'Eventos',
    AdminSectionCatalog.competitors => 'Competidores',
    AdminSectionCatalog.users => 'Usuarios',
    AdminSectionCatalog.rules => 'Reglamento',
    AdminSectionCatalog.settings => 'Configuración',
  };
}
