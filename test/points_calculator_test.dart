import 'package:flutter_test/flutter_test.dart';
import 'package:reciclame/features/recycling/domain/points_calculator.dart';
import 'package:reciclame/features/recycling/domain/recyclable_material.dart';

void main() {
  group('PointsCalculator', () {
    test('usa el puntaje por kilo de cada material', () {
      expect(PointsCalculator.pointsFor(RecyclableMaterial.glass, 1), 100);
      expect(PointsCalculator.pointsFor(RecyclableMaterial.plastic, 2.5), 300);
      expect(PointsCalculator.pointsFor(RecyclableMaterial.aluminum, 0.3), 45);
    });

    test('redondea al entero más cercano', () {
      expect(PointsCalculator.pointsFor(RecyclableMaterial.organic, 0.33), 17);
    });

    test('rechaza cantidades inválidas', () {
      for (final kg in [0.0, -1.0, double.nan, 50.5]) {
        expect(
          () => PointsCalculator.pointsFor(RecyclableMaterial.paper, kg),
          throwsArgumentError,
        );
      }
    });
  });
}
