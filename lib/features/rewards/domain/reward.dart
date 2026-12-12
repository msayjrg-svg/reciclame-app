import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento `recompensas/{id}`. Editable por la municipalidad (RF-09).
/// Catálogo base de la Municipalidad. Se carga en Firestore con
/// "Cargar datos iniciales" y la app lo muestra mientras tanto.
const defaultRewards = <Reward>[
  Reward(
    id: 'escombros',
    name: 'Retiro de escombros',
    description: 'Retiro municipal en tu domicilio',
    cost: 5000,
  ),
  Reward(
    id: 'plantas',
    name: 'Plantas para tu jardín',
    description: '3 plantas nativas del vivero municipal',
    cost: 1000,
  ),
  Reward(
    id: 'compost',
    name: 'Saco de compost (20 kg)',
    description: 'Compost del centro Orito',
    cost: 800,
  ),
  Reward(
    id: 'kit-bolsas',
    name: 'Kit de bolsas reutilizables',
    description: 'Set de 5 bolsas de tela',
    cost: 400,
  ),
];

/// Emoji de cada recompensa, según palabras de su nombre.
String rewardEmoji(Reward r) {
  final n = '${r.id} ${r.name}'.toLowerCase();
  if (n.contains('escombro') || n.contains('retiro')) return '🚛';
  if (n.contains('planta') || n.contains('vivero')) return '🪴';
  if (n.contains('compost')) return '🌱';
  if (n.contains('bolsa')) return '🛍️';
  return '🎁';
}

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
