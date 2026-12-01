import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../recycling/domain/recyclable_material.dart';

/// Datos iniciales que el funcionario municipal carga con un botón.
/// Las coordenadas de los puntos limpios son APROXIMADAS: deben confirmarse
/// con la municipalidad y corregirse en la consola de Firebase.
Future<void> loadSeedData(FirebaseFirestore db) async {
  final batch = db.batch();
  batch.set(
    db.collection(Col.config).doc('materiales'),
    PointsTable.defaults.toMap(),
  );

  const rewards = {
    'kit-bolsas': (
      'Kit de bolsas reutilizables',
      'Set de 5 bolsas de tela',
      400,
    ),
    'compost': ('Saco de compost (20 kg)', 'Compost del centro Orito', 800),
    'plantas': (
      'Plantas para tu jardín',
      '3 plantas nativas del vivero municipal',
      1000,
    ),
    'escombros': (
      'Retiro de escombros',
      'Retiro municipal en tu domicilio',
      5000,
    ),
  };
  rewards.forEach(
    (id, r) => batch.set(db.collection(Col.recompensas).doc(id), {
      'nombre': r.$1,
      'descripcion': r.$2,
      'costo': r.$3,
      'activa': true,
    }),
  );

  const points = {
    'acopio-hanga-roa': (
      'Centro de Acopio Hanga Roa',
      -27.1494,
      -109.4268,
      ['Plásticos', 'Vidrio', 'Papel', 'Latas'],
      'Lun a Vie 08:00 - 17:00',
    ),
    'tahai': (
      'Punto limpio Tahai',
      -27.1398,
      -109.4270,
      ['Plásticos', 'Latas'],
      'Todos los días',
    ),
    'mataveri': (
      'Punto limpio Mataveri',
      -27.1600,
      -109.4250,
      ['Plásticos', 'Vidrio', 'Latas'],
      'Todos los días',
    ),
    'caleta': (
      'Punto limpio Caleta Hanga Roa',
      -27.1460,
      -109.4300,
      ['Plásticos', 'Latas'],
      'Todos los días',
    ),
    'orito': (
      'Centro de compostaje Orito',
      -27.1650,
      -109.4130,
      ['Orgánicos', 'Poda'],
      'Lun a Vie 08:00 - 16:00',
    ),
  };
  points.forEach(
    (id, p) => batch.set(db.collection(Col.puntosLimpios).doc(id), {
      'nombre': p.$1,
      'ubicacion': GeoPoint(p.$2, p.$3),
      'materiales': p.$4,
      'horario': p.$5,
      'activo': true,
    }),
  );

  batch.set(db.collection('contenido_educativo').doc('video-plastico'), {
    'tipo': 'video',
    'titulo': 'Plástico: de fantástico a trágico (ONU Medio Ambiente)',
    'url': 'https://www.unep.org/es/noticias-y-reportajes/video/plastico-de-fantastico-tragico',
    'etiqueta': 'Contaminación mundial',
  });
  await batch.commit();
}
