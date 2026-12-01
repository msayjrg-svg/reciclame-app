/// Categorías de residuos y puntaje por kilo por defecto (prototipo v5).
///
/// El puntaje vigente se lee de `config/materiales` en Firestore, para que la
/// municipalidad pueda modificarlo; estos valores son el respaldo.
enum RecyclableMaterial {
  glass('Vidrio', 100),
  plastic('Plástico', 120),
  paper('Papel / Cartón', 80),
  aluminum('Aluminio / Lata', 150),
  organic('Orgánico', 50);

  const RecyclableMaterial(this.label, this.defaultPointsPerKg);

  final String label;
  final int defaultPointsPerKg;

  static RecyclableMaterial fromName(String name) =>
      values.firstWhere((m) => m.name == name, orElse: () => glass);
}

/// Tabla de puntaje vigente.
class PointsTable {
  const PointsTable(this._rates);

  factory PointsTable.fromMap(Map<String, dynamic>? data) => PointsTable({
    for (final m in RecyclableMaterial.values)
      m: (data?[m.name] as num?)?.toInt() ?? m.defaultPointsPerKg,
  });

  static final defaults = PointsTable.fromMap(null);

  final Map<RecyclableMaterial, int> _rates;

  int rate(RecyclableMaterial m) => _rates[m] ?? m.defaultPointsPerKg;

  Map<String, int> toMap() => {
    for (final e in _rates.entries) e.key.name: e.value,
  };
}
