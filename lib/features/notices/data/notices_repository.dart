import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/data/auth_repository.dart';

/// Tipos de aviso que publica la municipalidad.
enum NoticeType {
  emergencia('Emergencia', '🚨'),
  informacion('Información', '📢'),
  noticia('Noticia', '📰');

  const NoticeType(this.label, this.emoji);
  final String label;
  final String emoji;
}

/// Documento `avisos/{id}`: mensaje para todos los usuarios de la app.
class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.text,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String text;
  final NoticeType type;
  final DateTime createdAt;

  factory Notice.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Notice(
      id: doc.id,
      title: d['titulo'] as String? ?? '',
      text: d['texto'] as String? ?? '',
      type: NoticeType.values.firstWhere(
        (t) => t.name == d['tipo'],
        orElse: () => NoticeType.informacion,
      ),
      // Recién creado sin conexión aún no tiene hora del servidor.
      createdAt: (d['creadoEn'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class NoticesRepository {
  NoticesRepository(this._db);
  final FirebaseFirestore _db;

  /// Avisos del más nuevo al más antiguo.
  Stream<List<Notice>> watch() => _db
      .collection(Col.avisos)
      .snapshots()
      .map(
        (s) =>
            s.docs.map(Notice.fromDoc).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  /// Guarda en el perfil la hora de lectura: así el contador queda en cero
  /// también en otros teléfonos del mismo usuario.
  Future<void> markAllRead(String uid) => _db
      .collection(Col.usuarios)
      .doc(uid)
      .update({'avisosLeidosHasta': FieldValue.serverTimestamp()});

  /// Municipio: publica un aviso.
  Future<void> publish({
    required String title,
    required String text,
    required NoticeType type,
  }) => _db.collection(Col.avisos).add({
    'titulo': title,
    'texto': text,
    'tipo': type.name,
    'creadoEn': FieldValue.serverTimestamp(),
  });

  Future<void> delete(String id) => _db.collection(Col.avisos).doc(id).delete();
}

final noticesRepositoryProvider = Provider(
  (ref) => NoticesRepository(ref.watch(firestoreProvider)),
);

final noticesProvider = StreamProvider<List<Notice>>(
  (ref) => ref.watch(noticesRepositoryProvider).watch(),
);

/// Cantidad de avisos no leídos (número rojo de la campanita).
final unreadNoticesProvider = Provider<int>((ref) {
  final notices = ref.watch(noticesProvider).value ?? const [];
  final readUntil = ref.watch(currentProfileProvider).value?.noticesReadUntil;
  if (readUntil == null) return notices.length;
  return notices.where((n) => n.createdAt.isAfter(readUntil)).length;
});
