import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:reciclame/features/map/data/route_service.dart';

void main() {
  test('lee la ruta de OSRM (lng,lat → LatLng)', () {
    const body =
        '{"code":"Ok","routes":[{"distance":800.0,"geometry":{"type":"LineString",'
        '"coordinates":[[-109.4270,-27.1398],[-109.4269,-27.1450],[-109.4268,-27.1494]]}}]}';
    final r = RouteService.parseOsrm(body);
    expect(r.points, hasLength(3));
    expect(r.points.first, const LatLng(-27.1398, -109.4270));
    expect(r.meters, 800);
    expect(r.minutes, 10);
    expect(r.byStreets, isTrue);
  });

  test('sin internet usa línea recta', () {
    final r = RouteService.straightLine(
      const LatLng(-27.1398, -109.4270),
      const LatLng(-27.1494, -109.4268),
    );
    expect(r.points, hasLength(2));
    expect(r.byStreets, isFalse);
    expect(r.meters, greaterThan(1000));
  });
}
