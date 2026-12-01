import 'package:flutter_test/flutter_test.dart';
import 'package:reciclame/features/gamification/domain/gamification.dart';

void main() {
  test('niveles por puntos históricos', () {
    expect(Level.forPoints(0), Level.explorador);
    expect(Level.forPoints(1499), Level.explorador);
    expect(Level.forPoints(1500), Level.especialista);
    expect(Level.forPoints(99999), Level.guardian);
  });

  test('progreso hacia el siguiente nivel', () {
    expect(Level.explorador.progress(750), 0.5);
    expect(Level.guardian.progress(10000), 1);
  });

  test('insignias Huella, Sendero y Camino', () {
    expect(Insignia.unlocked(UserStats.empty), isEmpty);
    expect(
      Insignia.unlocked(
        const UserStats(lifetimePoints: 100, totalKg: 1, recordCount: 1),
      ),
      [Insignia.huella],
    );
    expect(
      Insignia.unlocked(
        const UserStats(lifetimePoints: 9000, totalKg: 120, recordCount: 12),
      ),
      Insignia.values,
    );
  });
}
