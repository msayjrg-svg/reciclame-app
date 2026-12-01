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
