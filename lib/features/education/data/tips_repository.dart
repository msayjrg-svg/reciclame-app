import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';

/// Tip del día a día para el reciclador: novedades, materiales, consejos.
class Tip {
  const Tip(
    this.emoji,
    this.title,
    this.text, {
    this.id = '',
    this.order = 0,
    this.titleEn,
    this.textEn,
  });
  final String id;
  final String? titleEn;
  final String? textEn;
  final String emoji;
  final String title;
  final String text;
  final int order;
}

/// Tips de partida. Se muestran mientras la municipalidad no cargue los
/// suyos (y sirven sin conexión).
const defaultTips = <Tip>[
  Tip(
    '🧴',
    'Enjuaga los envases',
    'Un envase limpio vale más: evita la contaminación cruzada en el centro de acopio.',
    titleEn: 'Rinse containers',
    textEn: 'A clean container is worth more: it avoids cross-contamination at the collection center.',
  ),
  Tip(
    '📦',
    'Aplasta el cartón',
    'Reducir el volumen permite que el contenedor de la isla rinda hasta 3 veces más.',
    titleEn: 'Flatten cardboard',
    textEn:
        'Reducing volume makes the island container last up to 3 times longer.',
  ),
  Tip(
    '🌿',
    'Composta lo orgánico',
    'Cáscaras y restos vegetales pueden volver a tu jardín como compost.',
    titleEn: 'Compost organics',
    textEn: 'Peels and plant scraps can return to your garden as compost.',
  ),
  Tip(
    '🐢',
    'Cuida el honu y la costa',
    'Un residuo en la calle termina en el mar: protege a las tortugas y peces de la isla.',
    titleEn: 'Protect the honu and the coast',
    textEn: 'Street litter ends up in the sea: protect the island\'s turtles and fish.',
  ),
  Tip(
    '🛍️',
    'Lleva tu bolsa',
    'Cada bolsa reutilizable evita cientos de bolsas plásticas que no tienen dónde ir en la isla.',
    titleEn: 'Bring your own bag',
    textEn: 'Each reusable bag avoids hundreds of plastic bags that have nowhere to go on the island.',
  ),
  Tip(
    '🥫',
    'Latas: aplasta y suma',
    'El aluminio es el material que más puntos entrega por kilo en Recíclame.',
    titleEn: 'Cans: crush and count',
    textEn: 'Aluminum is the material that earns the most points per kilo in Recíclame.',
  ),
];

/// Tips en `contenido_educativo` (tipo = tip), editables por el municipio.
final tipsProvider = StreamProvider<List<Tip>>((ref) {
  final FirebaseFirestore db = ref.watch(firestoreProvider);
  return db
      .collection(Col.contenido)
      .where('tipo', isEqualTo: 'tip')
      .snapshots()
      .map((s) {
        final tips =
            s.docs
                .map(
                  (d) => Tip(
                    d.data()['emoji'] as String? ?? '💡',
                    d.data()['titulo'] as String? ?? '',
                    d.data()['texto'] as String? ?? '',
                    id: d.id,
                    order: (d.data()['orden'] as num?)?.toInt() ?? 999,
                    titleEn: d.data()['tituloEn'] as String?,
                    textEn: d.data()['textoEn'] as String?,
                  ),
                )
                .where((t) => t.title.isNotEmpty)
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order));
        return tips.isEmpty ? defaultTips : tips;
      });
});

class TipsAdmin {
  TipsAdmin(this._db);
  final FirebaseFirestore _db;

  Future<void> add({
    required String emoji,
    required String title,
    required String text,
  }) => _db.collection(Col.contenido).add({
    'tipo': 'tip',
    'emoji': emoji.isEmpty ? '💡' : emoji,
    'titulo': title,
    'texto': text,
    // Los tips nuevos quedan primero.
    'orden': -(DateTime.now().millisecondsSinceEpoch ~/ 1000),
  });

  Future<void> delete(String id) =>
      _db.collection(Col.contenido).doc(id).delete();
}

final tipsAdminProvider = Provider(
  (ref) => TipsAdmin(ref.watch(firestoreProvider)),
);
