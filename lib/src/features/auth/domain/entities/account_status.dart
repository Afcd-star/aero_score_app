/// Estado de la cuenta de un usuario en el sistema.
///
/// Representa el ciclo de vida de una cuenta desde su creación hasta su
/// desactivación. La conversión desde y hacia el almacenamiento maneja
/// el valor desconocido como caso explícito, porque el backend puede
/// entregar estados nuevos que la app aún no reconozca.
enum AccountStatus {
  /// Cuenta aprobada y operativa.
  active('Active'),

  /// Cuenta pendiente de aprobación administrativa.
  pendingApproval('Pending Approval'),

  /// Cuenta desactivada, no puede iniciar sesión.
  inactive('Inactive'),

  /// Estado no reconocido por la app.
  unknown('Unknown');

  const AccountStatus(this.storageValue);

  /// Valor exacto que espera el backend.
  final String storageValue;

  /// Convierte desde la cadena del almacenamiento.
  ///
  /// Devuelve [unknown] si el valor no coincide con ningún estado
  /// conocido, en lugar de lanzar excepción, porque el backend puede
  /// evolucionar su esquema antes que la app.
  static AccountStatus fromStorage(String value) {
    return AccountStatus.values.firstWhere(
      (status) => status.storageValue == value,
      orElse: () => AccountStatus.unknown,
    );
  }

  /// Indica si la cuenta está aprobada y puede operar.
  bool get isApproved => this == active;

  /// Indica si la cuenta espera aprobación.
  bool get isPending => this == pendingApproval;

  /// Indica si la cuenta fue desactivada.
  bool get isInactive => this == inactive;

  /// Etiqueta legible para mostrar en la interfaz.
  String get label => switch (this) {
    active => 'Activo',
    pendingApproval => 'Pendiente',
    inactive => 'Inactivo',
    unknown => 'Desconocido',
  };
}
