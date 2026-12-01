import 'recyclable_material.dart';

/// Cálculo de puntos de un registro de reciclaje.
///
/// Esta misma regla se replicará en la Cloud Function, que es la fuente de
/// verdad; en el cliente solo se usa para mostrar puntos de forma optimista
/// mientras no hay conexión (RF-08).
abstract final class PointsCalculator {
  /// Máximo de kilos aceptados por registro autodeclarado (fase piloto).
  static const double maxKgPerRecord = 50;

  static int pointsFor(RecyclableMaterial material, double kg) {
    if (kg.isNaN || kg <= 0) {
      throw ArgumentError.value(kg, 'kg', 'debe ser mayor que 0');
    }
    if (kg > maxKgPerRecord) {
      throw ArgumentError.value(kg, 'kg', 'supera el máximo por registro');
    }
    return (material.pointsPerKg * kg).round();
  }
}
