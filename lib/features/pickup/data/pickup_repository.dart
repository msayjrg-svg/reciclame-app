import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/sync_errors.dart';
import '../../rewards/domain/reward.dart';
import '../domain/pickup_request.dart';

class PickupRepository {
  PickupRepository(this._db, {this.onSyncError});

  final FirebaseFirestore _db;
  final void Function(Object error)? onSyncError;

  /// Se puede pedir sin conexión: queda en la cola local de Firestore.
  String request({
    required String uid,
    required String userName,
    required PickupType type,
    required String address,
    required DateTime date,
    required String slot,
    String notes = '',
  }) {
    final ref = _db.collection(Col.retiros).doc();
    ref
        .set({
          'uid': uid,
          'usuarioNombre': userName,
          'tipo': type.name,
          'direccion': address.trim(),
          'fecha': Timestamp.fromDate(
            DateTime(date.year, date.month, date.day),
          ),
          'bloque': slot,
          'notas': notes.trim(),
          'estado': RequestStatus.pendiente.name,
          'creadoEn': FieldValue.serverTimestamp(),
        })
        .catchError((Object e) => onSyncError?.call(e));
    return ref.id;
  }

  Stream<List<PickupRequest>> watchMine(String uid) => _db
      .collection(Col.retiros)
      .where('uid', isEqualTo: uid)
      .snapshots(includeMetadataChanges: true)
      .map(_sorted);

  Stream<List<PickupRequest>> watchAll() =>
      _db.collection(Col.retiros).snapshots().map(_sorted);

  Future<void> setStatus(String id, RequestStatus status) =>
      _db.collection(Col.retiros).doc(id).update({'estado': status.name});

  static List<PickupRequest> _sorted(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(PickupRequest.fromDoc).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
}

final pickupRepositoryProvider = Provider(
  (ref) => PickupRepository(
    ref.watch(firestoreProvider),
    onSyncError: (e) => ref
        .read(syncErrorsProvider.notifier)
        .report('la solicitud de retiro', e),
  ),
);
