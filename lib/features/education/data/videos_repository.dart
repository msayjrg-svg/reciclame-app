import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';

class EduVideo {
  const EduVideo(this.title, this.url, this.tag);
  final String title;
  final String url;
  final String tag;
}

/// Videos en `contenido_educativo` (tipo = video), editables por la municipalidad.
final videosProvider = StreamProvider<List<EduVideo>>((ref) {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  return db
      .collection('contenido_educativo')
      .where('tipo', isEqualTo: 'video')
      .snapshots()
      .map(
        (s) => s.docs
            .map(
              (d) => EduVideo(
                d['titulo'] as String? ?? '',
                d['url'] as String? ?? '',
                d['etiqueta'] as String? ?? '',
              ),
            )
            .where((v) => v.url.isNotEmpty)
            .toList(),
      );
});
