import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';

class EduVideo {
  const EduVideo(
    this.title,
    this.url,
    this.tag, {
    this.id = '',
    this.order = 0,
  });
  final String id;
  final String title;
  final String url;
  final String tag;
  final int order;
}

CollectionReference<Map<String, dynamic>> _col(FirebaseFirestore db) =>
    db.collection('contenido_educativo');

/// Videos en `contenido_educativo` (tipo = video), editables por la
/// municipalidad desde su panel.
final videosProvider = StreamProvider<List<EduVideo>>((ref) {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  return _col(db)
      .where('tipo', isEqualTo: 'video')
      .snapshots()
      .map(
        (s) =>
            s.docs
                .map(
                  (d) => EduVideo(
                    d['titulo'] as String? ?? '',
                    d['url'] as String? ?? '',
                    d['etiqueta'] as String? ?? '',
                    id: d.id,
                    order: (d.data()['orden'] as num?)?.toInt() ?? 999,
                  ),
                )
                .where((v) => v.url.isNotEmpty)
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order)),
      );
});

class VideosAdmin {
  VideosAdmin(this._db);
  final FirebaseFirestore _db;

  Future<void> add({
    required String title,
    required String url,
    String tag = '',
  }) => _col(_db).add({
    'tipo': 'video',
    'titulo': title,
    'url': url,
    'etiqueta': tag,
    'orden': DateTime.now().millisecondsSinceEpoch ~/ 1000,
  });

  Future<void> delete(String id) => _col(_db).doc(id).delete();
}

final videosAdminProvider = Provider(
  (ref) => VideosAdmin(ref.watch(firestoreProvider)),
);
