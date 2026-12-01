import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `true` cuando el teléfono tiene alguna red disponible.
///
/// Ojo: tener red no garantiza llegar a Firebase; la confirmación real de
/// sincronización vendrá de los metadatos de Firestore (hasPendingWrites).
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool hasNetwork(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);
  yield hasNetwork(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(hasNetwork).distinct();
});
