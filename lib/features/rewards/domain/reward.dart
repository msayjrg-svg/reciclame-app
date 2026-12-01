import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento `recompensas/{id}`. Editable por la municipalidad (RF-09).
class Reward {
  const Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    this.active = true,
  });

  final String id;
  final String name;
  final String description;
  final int cost;
  final bool active;

  factory Reward.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Reward(
      id: doc.id,
      name: d['nombre'] as String? ?? '',
      description: d['descripcion'] as String? ?? '',
      cost: (d['costo'] as num?)?.toInt() ?? 0,
      active: d['activa'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'nombre': name,
    'descripcion': description,
    'costo': cost,
    'activa': active,
  };
}

enum RequestStatus {
  pendiente('Pendiente'),
  aprobado('Aprobado'),
  entregado('Entregado'),
  rechazado('Rechazado');

  const RequestStatus(this.label);
  final String label;

  static RequestStatus fromName(String? n) =>
      values.firstWhere((s) => s.name == n, orElse: () => pendiente);
}

/// Documento `canjes/{id}`.
class Redemption {
  const Redemption({
    required this.id,
    required this.uid,
    required this.rewardName,
    required this.cost,
    required this.status,
    this.createdAt,
    this.userName,
  });

  final String id;
  final String uid;
  final String rewardName;
  final int cost;
  final RequestStatus status;
  final DateTime? createdAt;
  final String? userName;

  factory Redemption.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Redemption(
      id: doc.id,
      uid: d['uid'] as String,
      rewardName: d['recompensaNombre'] as String? ?? '',
      cost: (d['costo'] as num?)?.toInt() ?? 0,
      status: RequestStatus.fromName(d['estado'] as String?),
      createdAt: (d['creadoEn'] as Timestamp?)?.toDate(),
      userName: d['usuarioNombre'] as String?,
    );
  }
}
