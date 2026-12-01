/// Categorías y puntaje por kilo tomados del prototipo v5 (Figura 15).
enum RecyclableMaterial {
  glass('Vidrio', 100),
  plastic('Plástico', 120),
  paper('Papel / Cartón', 80),
  aluminum('Aluminio / Lata', 150),
  organic('Orgánico', 50);

  const RecyclableMaterial(this.label, this.pointsPerKg);

  final String label;
  final int pointsPerKg;
}
