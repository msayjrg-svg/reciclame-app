import 'package:flutter_test/flutter_test.dart';
import 'package:reciclame/features/recycling/domain/points_calculator.dart';
import 'package:reciclame/features/recycling/domain/recyclable_material.dart';

void main() {
  final t = PointsTable.defaults;

  test('usa el puntaje por kilo de cada material', () {
    expect(
      PointsCalculator.pointsFor(t.rate(RecyclableMaterial.glass), 1),
      100,
    );
    expect(
      PointsCalculator.pointsFor(t.rate(RecyclableMaterial.plastic), 2.5),
      300,
    );
    expect(
      PointsCalculator.pointsFor(t.rate(RecyclableMaterial.aluminum), 0.3),
      45,
    );
  });

  test('redondea al entero más cercano', () {
    expect(PointsCalculator.pointsFor(50, 0.33), 17);
  });

  test('rechaza cantidades inválidas', () {
    for (final kg in [0.0, -1.0, double.nan, 50.5]) {
      expect(() => PointsCalculator.pointsFor(80, kg), throwsArgumentError);
    }
  });

  test('la tabla toma valores de config y usa los por defecto si faltan', () {
    final custom = PointsTable.fromMap({'glass': 200});
    expect(custom.rate(RecyclableMaterial.glass), 200);
    expect(custom.rate(RecyclableMaterial.organic), 50);
  });
}
