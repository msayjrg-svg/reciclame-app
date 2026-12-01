import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/points_calculator.dart';
import '../domain/recyclable_material.dart';
import '../domain/recycling_record.dart';

/// Registro de reciclaje con soporte sin conexión (RF-08).
///
/// Se usa un `WriteBatch` (no una transacción) porque los batch se guardan
/// en la caché local y se envían solos al volver la señal. El ID se genera
/// en el teléfono, así que reenviar el mismo registro no lo duplica.
class RecyclingRepository {
  RecyclingRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _configRef =>
      _db.collection(Col.config).doc('materiales');

  Stream<PointsTable> watchPointsTable() => _configRef
      .snapshots()
      .map((s) => PointsTable.fromMap(s.data()))
      .handleError((_) {});

  /// Lee la tabla desde la caché si no hay red.
  Future<PointsTable> currentPointsTable() async {
    try {
      final snap = await _configRef.get();
      return PointsTable.fromMap(snap.data());
    } on FirebaseException {
      return PointsTable.defaults;
    }
  }

  /// Guarda el registro y suma los puntos al usuario en una sola escritura.
  /// No espera al servidor: devuelve los puntos apenas queda en la caché.
  Future<int> register({
    required String uid,
    required RecyclableMaterial material,
    required double kg,
    PointsTable? table,
  }) async {
    final rates = table ?? await currentPointsTable();
    final points = PointsCalculator.pointsFor(rates.rate(material), kg);
    final recordRef = _db.collection(Col.registros).doc();
    final userRef = _db.collection(Col.usuarios).doc(uid);

    final batch = _db.batch()
      ..set(recordRef, {
        'uid': uid,
        'material': material.name,
        'kg': kg,
        'puntos': points,
        'creadoEn': FieldValue.serverTimestamp(),
        'creadoLocal': DateTime.now().millisecondsSinceEpoch,
      })
      ..update(userRef, {
        'puntos': FieldValue.increment(points),
        'puntosHistoricos': FieldValue.increment(points),
        'kgTotal': FieldValue.increment(kg),
        'registros': FieldValue.increment(1),
        'kgPorMaterial.${material.name}': FieldValue.increment(kg),
        'ultimoRegistroId': recordRef.id,
      });
    // Sin red el Future no se completa hasta sincronizar, por eso no se espera.
    // ignore: unawaited_futures
    batch.commit().catchError((_) {});
    return points;
  }

  Stream<List<RecyclingRecord>> watchHistory(String uid, {int limit = 100}) =>
      _db
          .collection(Col.registros)
          .where('uid', isEqualTo: uid)
          .orderBy('creadoLocal', descending: true)
          .limit(limit)
          .snapshots(includeMetadataChanges: true)
          .map((s) => s.docs.map(RecyclingRecord.fromDoc).toList());
}

final recyclingRepositoryProvider = Provider(
  (ref) => RecyclingRepository(ref.watch(firestoreProvider)),
);

final pointsTableProvider = StreamProvider<PointsTable>(
  (ref) => ref.watch(recyclingRepositoryProvider).watchPointsTable(),
);
