import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/sync_errors.dart';
import '../../community/domain/sector.dart';
import '../domain/points_calculator.dart';
import '../domain/recyclable_material.dart';
import '../domain/recycling_record.dart';

/// Registro de reciclaje con soporte sin conexión (RF-08).
///
/// Se usa un `WriteBatch` (no una transacción) porque los batch se guardan
/// en la caché local y se envían solos al volver la señal. El ID se genera
/// en el teléfono, así que reenviar el mismo registro no lo duplica.
class RecyclingRepository {
  RecyclingRepository(this._db, {this.onSyncError});

  final FirebaseFirestore _db;
  final void Function(Object error)? onSyncError;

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
    String? sector,
  }) async {
    final rates = table ?? await currentPointsTable();
    final points = PointsCalculator.pointsFor(rates.rate(material), kg);
    final recordRef = _db.collection(Col.registros).doc();
    final userRef = _db.collection(Col.usuarios).doc(uid);
    final mes = monthKey(DateTime.now());

    final batch = _db.batch()
      ..set(recordRef, {
        'uid': uid,
        'material': material.name,
        'kg': kg,
        'puntos': points,
        'mes': mes,
        // Sector del vecino, para el reporte mensual por sector.
        if (sector != null && sector.isNotEmpty) 'sector': sector,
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
    // Comunidad Umanga: el reciclaje también suma al sector del vecino.
    if (sector != null && sector.isNotEmpty) {
      batch.update(_db.collection(Col.sectores).doc(sector), {
        'puntos': FieldValue.increment(points),
        'kg': FieldValue.increment(kg),
        'kgMes.$mes': FieldValue.increment(kg),
      });
    }
    // Sin red el Future no se completa hasta sincronizar, por eso no se espera.
    // ignore: unawaited_futures
    batch.commit().catchError((Object e) => onSyncError?.call(e));
    return points;
  }

  /// Se ordena en el teléfono para no depender de un índice compuesto
  /// en Firestore (sin ese índice la consulta fallaba y el historial
  /// quedaba vacío).
  Stream<List<RecyclingRecord>> watchHistory(String uid) => _db
      .collection(Col.registros)
      .where('uid', isEqualTo: uid)
      .snapshots(includeMetadataChanges: true)
      .map(
        (s) =>
            s.docs.map(_tryParse).whereType<RecyclingRecord>().toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );
}

/// Un documento con datos inesperados no debe romper todo el historial.
RecyclingRecord? _tryParse(DocumentSnapshot<Map<String, dynamic>> doc) {
  try {
    return RecyclingRecord.fromDoc(doc);
  } catch (_) {
    return null;
  }
}

final recyclingRepositoryProvider = Provider(
  (ref) => RecyclingRepository(
    ref.watch(firestoreProvider),
    onSyncError: (e) => ref
        .read(syncErrorsProvider.notifier)
        .report('un registro de reciclaje', e),
  ),
);

final pointsTableProvider = StreamProvider<PointsTable>(
  (ref) => ref.watch(recyclingRepositoryProvider).watchPointsTable(),
);
