/// Cálculo de puntos de un registro de reciclaje.
///
/// Las reglas de Firestore verifican el mismo cálculo (con tolerancia de
/// redondeo), de modo que un cliente no puede asignarse puntos de más.
abstract final class PointsCalculator {
  /// Máximo de kilos aceptados por registro autodeclarado (fase piloto).
  static const double maxKgPerRecord = 50;

  static int pointsFor(int pointsPerKg, double kg) {
    validateKg(kg);
    return (pointsPerKg * kg).round();
  }

  static void validateKg(double kg) {
    if (kg.isNaN || kg <= 0) {
      throw ArgumentError.value(kg, 'kg', 'debe ser mayor que 0');
    }
    if (kg > maxKgPerRecord) {
      throw ArgumentError.value(kg, 'kg', 'supera el máximo por registro');
    }
  }
}
