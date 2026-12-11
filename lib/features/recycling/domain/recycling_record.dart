import 'package:cloud_firestore/cloud_firestore.dart';

import 'recyclable_material.dart';

/// Documento inmutable `registros_reciclaje/{id}`.
class RecyclingRecord {
  const RecyclingRecord({
    required this.id,
    required this.uid,
    required this.material,
    required this.kg,
    required this.points,
    required this.createdAt,
    this.pendingSync = false,
    this.sector,
  });

  /// Sector del vecino al momento de reciclar (puede faltar).
  final String? sector;

  final String id;
  final String uid;
  final RecyclableMaterial material;
  final double kg;
  final int points;
  final DateTime createdAt;

  /// `true` mientras el registro solo existe en el teléfono (RF-08).
  final bool pendingSync;

  factory RecyclingRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return RecyclingRecord(
      id: doc.id,
      uid: d['uid'] as String,
      material: RecyclableMaterial.fromName(d['material'] as String),
      kg: (d['kg'] as num).toDouble(),
      points: (d['puntos'] as num).toInt(),
      // Sin conexión, serverTimestamp aún no existe: se usa la hora local.
      createdAt:
          (d['creadoEn'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(
            (d['creadoLocal'] as num?)?.toInt() ?? 0,
          ),
      pendingSync: doc.metadata.hasPendingWrites,
      sector: d['sector'] as String?,
    );
  }
}
