/// Perfiles de usuario definidos en RF-01 (Ley N.º 21.070).
enum UserRole {
  resident,
  tourist,
  municipal;

  String get label => switch (this) {
    UserRole.resident => 'Residente',
    UserRole.tourist => 'Turista / Visitante',
    UserRole.municipal => 'Funcionario municipal',
  };

  String get description => switch (this) {
    UserRole.resident => 'Vivo en Rapa Nui. Quiero registrar mi reciclaje, sumar puntos y canjear recompensas.',
    UserRole.tourist => 'Estoy de visita. Quiero ubicar puntos limpios, conocer las normas y aprender palabras en rapanui.',
    UserRole.municipal => 'Acceso al panel de administración, indicadores territoriales y reportes.',
  };

  /// Funcionalidades habilitadas por perfil (RBAC). En producción el rol
  /// viaja como custom claim del token de Firebase Auth.
  bool get canRecycle => this == UserRole.resident;
  bool get canRedeem => this == UserRole.resident;
  bool get canAdminister => this == UserRole.municipal;
}
