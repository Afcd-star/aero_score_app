// lib/src/features/admin/presentation/admin_section_ui.dart
import 'package:aero_score_app/src/features/admin/domain/admin_section.dart';
import 'package:flutter/material.dart';

/// Proyecciones visuales de las secciones del panel.
///
/// Vive en presentacion porque IconData es un tipo de Flutter.
/// Se conservan dos familias de iconos para no alterar el aspecto
/// actual: linea solida en el menu lateral y redondeada en la barra
/// inferior.
///
/// El acento por seccion se retiro por decision del autor: el color del
/// catalogo carga significado, rol, facultad o estado semantico, y siete
/// tonos arbitrarios para siete entradas de menu eran decoracion que
/// colisionaba con los tonos de rol. El menu lateral usa ahora el mismo
/// criterio que la barra inferior, texto variante del esquema en inactivo
/// y degradado de marca en activo.
extension AdminSectionUi on AdminSection {
  /// Icono de linea solida para el menu lateral.
  IconData get iconOutlined => switch (this) {
    AdminSection.home => Icons.home,
    AdminSection.teams => Icons.people,
    AdminSection.events => Icons.event,
    AdminSection.competitors => Icons.person,
    AdminSection.users => Icons.manage_accounts,
    AdminSection.rules => Icons.description,
    AdminSection.settings => Icons.settings,
  };

  /// Icono redondeado para la barra inferior.
  IconData get iconRounded => switch (this) {
    AdminSection.home => Icons.home_rounded,
    AdminSection.teams => Icons.groups_rounded,
    AdminSection.events => Icons.event_rounded,
    AdminSection.competitors => Icons.person_rounded,
    AdminSection.users => Icons.manage_accounts_rounded,
    AdminSection.rules => Icons.description_rounded,
    AdminSection.settings => Icons.settings_rounded,
  };
}
