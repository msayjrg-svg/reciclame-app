import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

/// Documento `puntos_limpios/{id}`. Lo administra la municipalidad, y los
/// cambios llegan a los teléfonos en tiempo real.
class CleanPoint {
  const CleanPoint({
    required this.id,
    required this.name,
    required this.position,
    required this.materials,
    this.schedule = '',
    this.active = true,
  });

  final String id;
  final String name;
  final LatLng position;
  final List<String> materials;
  final String schedule;
  final bool active;

  factory CleanPoint.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final geo = d['ubicacion'];
    final pos = geo is GeoPoint
        ? LatLng(geo.latitude, geo.longitude)
        : LatLng((d['lat'] as num).toDouble(), (d['lng'] as num).toDouble());
    return CleanPoint(
      id: doc.id,
      name: d['nombre'] as String? ?? '',
      position: pos,
      materials: List<String>.from(d['materiales'] as List? ?? const []),
      schedule: d['horario'] as String? ?? '',
      active: d['activo'] as bool? ?? true,
    );
  }
}

/// Puntos limpios base (coordenadas APROXIMADAS, a confirmar con la
/// municipalidad). Se cargan con "Cargar datos iniciales" y la app los
/// muestra mientras no haya puntos en Firestore.
const defaultCleanPoints = <CleanPoint>[
  CleanPoint(
    id: 'acopio-hanga-roa',
    name: 'Centro de Acopio Hanga Roa',
    position: LatLng(-27.1494, -109.4268),
    materials: ['Plásticos', 'Vidrio', 'Papel', 'Latas'],
    schedule: 'Lun a Vie 08:00 - 17:00',
  ),
  CleanPoint(
    id: 'tahai',
    name: 'Punto limpio Tahai',
    position: LatLng(-27.1398, -109.4270),
    materials: ['Plásticos', 'Latas'],
    schedule: 'Todos los días',
  ),
  CleanPoint(
    id: 'mataveri',
    name: 'Punto limpio Mataveri',
    position: LatLng(-27.1600, -109.4250),
    materials: ['Plásticos', 'Vidrio', 'Latas'],
    schedule: 'Todos los días',
  ),
  CleanPoint(
    id: 'caleta',
    name: 'Punto limpio Caleta Hanga Roa',
    position: LatLng(-27.1460, -109.4300),
    materials: ['Plásticos', 'Latas'],
    schedule: 'Todos los días',
  ),
  CleanPoint(
    id: 'orito',
    name: 'Centro de compostaje Orito',
    position: LatLng(-27.1650, -109.4130),
    materials: ['Orgánicos', 'Poda'],
    schedule: 'Lun a Vie 08:00 - 16:00',
  ),
];

/// Punto limpio más cercano a [me] y su distancia en metros, o null si
/// no hay puntos. Usa la distancia real sobre la Tierra (Vincenty).
({CleanPoint point, double meters})? nearestCleanPoint(
  LatLng me,
  List<CleanPoint> points,
) {
  const distance = Distance();
  ({CleanPoint point, double meters})? best;
  for (final p in points) {
    final m = distance(me, p.position).toDouble();
    if (best == null || m < best.meters) best = (point: p, meters: m);
  }
  return best;
}

/// "350 m" o "1.2 km".
String formatDistance(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1)} km';
