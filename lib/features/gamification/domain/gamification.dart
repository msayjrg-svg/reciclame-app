/// Niveles e insignias (RF-03), definidos por Mario.
///
/// Se calculan a partir de las estadísticas acumuladas del usuario, por lo
/// que no necesitan lógica de servidor. Los umbrales son una propuesta y se
/// pueden ajustar aquí.
library;

class UserStats {
  const UserStats({
    required this.lifetimePoints,
    required this.totalKg,
    required this.recordCount,
  });

  /// Puntos ganados en total (no baja al canjear; el saldo es otro campo).
  final int lifetimePoints;
  final double totalKg;
  final int recordCount;

  static const empty = UserStats(lifetimePoints: 0, totalKg: 0, recordCount: 0);
}

enum Level {
  explorador('Explorador', 0),
  especialista('Especialista', 1500),
  guardian('Guardián', 6000);

  const Level(this.label, this.minPoints);

  final String label;
  final int minPoints;

  static Level forPoints(int points) =>
      values.lastWhere((l) => points >= l.minPoints);

  Level? get next => index + 1 < values.length ? values[index + 1] : null;

  /// Avance (0 a 1) hacia el siguiente nivel; 1 si ya es el máximo.
  double progress(int points) {
    final n = next;
    if (n == null) return 1;
    return ((points - minPoints) / (n.minPoints - minPoints)).clamp(0, 1);
  }
}

enum Insignia {
  huella('Huella', 'Tu primer reciclaje registrado'),
  sendero('Sendero', '10 reciclajes registrados'),
  camino('Camino', '100 kg reciclados en total');

  const Insignia(this.label, this.description);

  final String label;
  final String description;

  bool isUnlocked(UserStats s) => switch (this) {
    Insignia.huella => s.recordCount >= 1,
    Insignia.sendero => s.recordCount >= 10,
    Insignia.camino => s.totalKg >= 100,
  };

  static List<Insignia> unlocked(UserStats s) =>
      values.where((b) => b.isUnlocked(s)).toList();
}

/// Misión del día: cambia cada día y propone reciclar un material.
/// Por ahora es un desafío sin puntos extra (pendiente de definir con Mario).
class DailyMission {
  const DailyMission(this.material, this.kg, this.emoji);

  /// Nombre del material (`RecyclableMaterial.name`).
  final String material;
  final double kg;
  final String emoji;

  static const _rotation = [
    DailyMission('glass', 2, '🍾'),
    DailyMission('plastic', 1, '🧴'),
    DailyMission('paper', 2, '📦'),
    DailyMission('aluminum', 0.5, '🥫'),
    DailyMission('organic', 3, '🌿'),
  ];

  /// La misión de una fecha (la misma para todos ese día).
  static DailyMission forDay(DateTime d) {
    final day = DateTime.utc(d.year, d.month, d.day);
    final n = day.difference(DateTime.utc(2026)).inDays;
    return _rotation[n % _rotation.length];
  }
}

/// CO₂ evitado aproximado por kg reciclado (kg CO₂e / kg). Son valores de
/// referencia promedio; sirven para mostrar el impacto, no para reportes.
const co2PerKg = {
  'glass': 0.3,
  'plastic': 1.5,
  'paper': 0.9,
  'aluminum': 9.0,
  'organic': 0.5,
};

double co2Avoided(Map<String, double> kgByMaterial) => kgByMaterial.entries
    .fold(0, (sum, e) => sum + e.value * (co2PerKg[e.key] ?? 0));
