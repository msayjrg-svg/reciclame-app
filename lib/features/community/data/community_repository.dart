import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/sync_errors.dart';
import '../domain/sector.dart';

/// Comunidad Umanga: ranking de sectores y unirse a uno.
class CommunityRepository {
  CommunityRepository(this._db, {this.onSyncError});

  final FirebaseFirestore _db;
  final void Function(Object error)? onSyncError;

  /// Sectores ordenados por puntos (mayor a menor).
  Stream<List<Sector>> watchSectors() => _db
      .collection(Col.sectores)
      .snapshots()
      .map(
        (s) =>
            s.docs.map(Sector.fromDoc).toList()
              ..sort((a, b) => b.points.compareTo(a.points)),
      );

  Stream<Challenge> watchChallenge() => _db
      .collection(Col.config)
      .doc('desafio')
      .snapshots()
      .map((s) => Challenge.fromMap(s.data()))
      .handleError((_) {});

  /// Une al vecino a un sector. En el mismo batch suma 1 vecino al sector
  /// nuevo y resta 1 al anterior (las reglas de Firestore lo exigen).
  /// Funciona sin conexión: se envía al volver la señal.
  void join({required String uid, required String sectorId, String? from}) {
    if (sectorId == from) return;
    final batch = _db.batch()
      ..update(_db.collection(Col.usuarios).doc(uid), {'sector': sectorId})
      ..update(_db.collection(Col.sectores).doc(sectorId), {
        'vecinos': FieldValue.increment(1),
      });
    if (from != null && from.isNotEmpty) {
      batch.update(_db.collection(Col.sectores).doc(from), {
        'vecinos': FieldValue.increment(-1),
      });
    }
    batch.commit().catchError((Object e) => onSyncError?.call(e));
  }

  /// Municipio: crea un sector nuevo.
  Future<void> addSector(String name) =>
      _db.collection(Col.sectores).add(Sector.newData(name));

  /// Municipio: cambia el desafío del mes.
  Future<void> saveChallenge(Challenge c) => _db
      .collection(Col.config)
      .doc('desafio')
      .set({'titulo': c.title, 'metaKg': c.goalKg});
}

final communityRepositoryProvider = Provider(
  (ref) => CommunityRepository(
    ref.watch(firestoreProvider),
    onSyncError: (e) =>
        ref.read(syncErrorsProvider.notifier).report('tu unión al sector', e),
  ),
);

final sectorsProvider = StreamProvider<List<Sector>>(
  (ref) => ref.watch(communityRepositoryProvider).watchSectors(),
);

final challengeProvider = StreamProvider<Challenge>(
  (ref) => ref.watch(communityRepositoryProvider).watchChallenge(),
);
