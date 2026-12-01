import 'package:cloud_firestore/cloud_firestore.dart';

import '../../rewards/domain/reward.dart';

enum PickupType {
  reciclables('Reciclables (vidrio, plástico, papel, latas)'),
  organicos('Orgánicos / poda'),
  voluminosos('Voluminosos');

  const PickupType(this.label);
  final String label;

  static PickupType fromName(String? n) =>
      values.firstWhere((t) => t.name == n, orElse: () => reciclables);
}

abstract final class PickupSlots {
  static const all = ['08:00 - 10:00', '10:00 - 14:00', '14:00 - 17:00'];
}

/// Documento `solicitudes_retiro/{id}`.
class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.uid,
    required this.type,
    required this.address,
    required this.date,
    required this.slot,
    required this.status,
    this.notes = '',
    this.userName,
    this.pendingSync = false,
  });

  final String id;
  final String uid;
  final PickupType type;
  final String address;
  final DateTime date;
  final String slot;
  final RequestStatus status;
  final String notes;
  final String? userName;
  final bool pendingSync;

  factory PickupRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return PickupRequest(
      id: doc.id,
      uid: d['uid'] as String,
      type: PickupType.fromName(d['tipo'] as String?),
      address: d['direccion'] as String? ?? '',
      date: (d['fecha'] as Timestamp).toDate(),
      slot: d['bloque'] as String? ?? '',
      status: RequestStatus.fromName(d['estado'] as String?),
      notes: d['notas'] as String? ?? '',
      userName: d['usuarioNombre'] as String?,
      pendingSync: doc.metadata.hasPendingWrites,
    );
  }
}
