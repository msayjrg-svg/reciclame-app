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
