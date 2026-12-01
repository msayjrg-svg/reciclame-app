import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/reward.dart';

class InsufficientPointsException implements Exception {
  const InsufficientPointsException(this.missing);
  final int missing;
}

class RewardsRepository {
  RewardsRepository(this._db);

  final FirebaseFirestore _db;

  Stream<List<Reward>> watchRewards({bool onlyActive = true}) {
    Query<Map<String, dynamic>> q = _db.collection(Col.recompensas);
    if (onlyActive) q = q.where('activa', isEqualTo: true);
    return q.snapshots().map(
      (s) =>
          s.docs.map(Reward.fromDoc).toList()
            ..sort((a, b) => a.cost.compareTo(b.cost)),
    );
  }

  /// Canje en una transacción: requiere conexión porque el servidor debe
  /// confirmar el saldo. Las reglas validan que se descuente el costo exacto.
  Future<void> redeem({required String uid, required String rewardId}) {
    return _db.runTransaction((tx) async {
      final userRef = _db.collection(Col.usuarios).doc(uid);
      final rewardRef = _db.collection(Col.recompensas).doc(rewardId);
      final user = await tx.get(userRef);
      final reward = Reward.fromDoc(await tx.get(rewardRef));
      final balance = (user.data()?['puntos'] as num?)?.toInt() ?? 0;
      if (!reward.active) throw StateError('Recompensa no disponible');
      if (balance < reward.cost) {
        throw InsufficientPointsException(reward.cost - balance);
      }
      final redemptionRef = _db.collection(Col.canjes).doc();
      tx.set(redemptionRef, {
        'uid': uid,
        'usuarioNombre': user.data()?['nombre'],
        'recompensaId': rewardId,
        'recompensaNombre': reward.name,
        'costo': reward.cost,
        'estado': RequestStatus.pendiente.name,
        'creadoEn': FieldValue.serverTimestamp(),
      });
      tx.update(userRef, {
        'puntos': FieldValue.increment(-reward.cost),
        'ultimoCanjeId': redemptionRef.id,
      });
    });
  }

  Stream<List<Redemption>> watchMyRedemptions(String uid) => _db
      .collection(Col.canjes)
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map(_sorted);

  Stream<List<Redemption>> watchAllRedemptions() =>
      _db.collection(Col.canjes).snapshots().map(_sorted);

  static List<Redemption> _sorted(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(Redemption.fromDoc).toList()..sort(
        (a, b) => (b.createdAt ?? DateTime(3000)).compareTo(
          a.createdAt ?? DateTime(3000),
        ),
      );

  /// Municipalidad: cambia el estado. Si se rechaza, devuelve los puntos.
  Future<void> setStatus(Redemption r, RequestStatus status) {
    final batch = _db.batch()
      ..update(_db.collection(Col.canjes).doc(r.id), {'estado': status.name});
    if (status == RequestStatus.rechazado &&
        r.status != RequestStatus.rechazado) {
      batch.update(_db.collection(Col.usuarios).doc(r.uid), {
        'puntos': FieldValue.increment(r.cost),
      });
    }
    return batch.commit();
  }

  Future<void> saveReward(Reward reward) {
    final col = _db.collection(Col.recompensas);
    final ref = reward.id.isEmpty ? col.doc() : col.doc(reward.id);
    return ref.set(reward.toMap());
  }
}

final rewardsRepositoryProvider = Provider(
  (ref) => RewardsRepository(ref.watch(firestoreProvider)),
);

final activeRewardsProvider = StreamProvider<List<Reward>>(
  (ref) => ref.watch(rewardsRepositoryProvider).watchRewards(),
);
