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

/// Videos sugeridos de enseñanza de reciclaje. La app los muestra
/// mientras la municipalidad no haya agregado videos propios (o sin
/// conexión), así la sección nunca queda vacía.
const defaultVideos = <EduVideo>[
  EduVideo(
    'Plástico: de fantástico a trágico',
    'https://www.unep.org/es/noticias-y-reportajes/video/plastico-de-fantastico-tragico',
    'Contaminación mundial · ONU Medio Ambiente',
    id: 'video-plastico',
    order: 0,
  ),
  EduVideo(
    'La Ruta del Plástico: Rapa Nui, la isla de plástico',
    'https://www.nationalgeographicla.com/video/tv/explorer-investigation-la-ruta-del-plastico-rapa-nui-la-isla-de-plastico',
    'Rapa Nui · National Geographic',
    id: 'video-ruta-plastico',
    order: 1,
  ),
  EduVideo(
    'Rapa Nui contra toneladas de plástico (en inglés)',
    'https://www.pbs.org/newshour/extra/daily-videos/pristine-rapa-nui-easter-island-battles-tons-of-plastic-pollution',
    'Rapa Nui · PBS NewsHour',
    id: 'video-pbs-rapanui',
    order: 2,
  ),
  EduVideo(
    'Mil kilos de basura recolectados en Rapa Nui',
    'https://www.chilevision.cl/noticias/reportajes/cronicas/mil-kilos-de-basura-fueron-recolectados-en-rapa-nui/',
    'Rapa Nui · Chilevisión',
    id: 'video-mil-kilos',
    order: 3,
  ),
  EduVideo(
    'Reciclar es la cumbia (campaña del Gobierno de Chile)',
    'https://www.eldinamo.cl/pais/2023/09/14/video-reciclar-es-la-cumbia-grupo-red-reversiona-un-clasico-para-campana-del-gobierno/',
    'Cómo reciclar · Campaña nacional',
    id: 'video-reciclar-cumbia',
    order: 4,
  ),
];

/// Videos que ve el usuario: los de la municipalidad o, si no hay
/// ninguno (o falla la conexión), los sugeridos.
final educationVideosProvider = Provider<List<EduVideo>>((ref) {
  final videos = ref.watch(videosProvider);
  final list = videos.value ?? const <EduVideo>[];
  return list.isEmpty ? defaultVideos : list;
});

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
