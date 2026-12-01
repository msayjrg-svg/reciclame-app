import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/clean_point.dart';

final cleanPointsProvider = StreamProvider<List<CleanPoint>>((ref) {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  return db
      .collection(Col.puntosLimpios)
      .where('activo', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map(CleanPoint.fromDoc).toList());
});
