import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:reciclame/features/map/domain/clean_point.dart';

void main() {
  test('encuentra el punto limpio más cercano y su distancia', () {
    // Cerca de Tahai.
    final r = nearestCleanPoint(
      const LatLng(-27.1400, -109.4272),
      defaultCleanPoints,
    )!;
    expect(r.point.id, 'tahai');
    expect(r.meters, lessThan(50));
    // Cerca del aeropuerto de Mataveri.
    expect(
      nearestCleanPoint(
        const LatLng(-27.1605, -109.4255),
        defaultCleanPoints,
      )!.point.id,
      'mataveri',
    );
    expect(nearestCleanPoint(const LatLng(0, 0), const []), isNull);
    expect(formatDistance(350.4), '350 m');
    expect(formatDistance(1540), '1.5 km');
  });
}
