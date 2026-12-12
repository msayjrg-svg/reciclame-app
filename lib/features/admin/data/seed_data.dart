import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../community/domain/sector.dart';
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

  // Videos sugeridos (revisar y reemplazar por los definitivos desde el
  // panel municipal, pestaña Videos).
  const videos = {
    'video-plastico': (
      'Plástico: de fantástico a trágico',
      'https://www.unep.org/es/noticias-y-reportajes/video/plastico-de-fantastico-tragico',
      'Contaminación mundial · ONU Medio Ambiente',
    ),
    'video-ruta-plastico': (
      'La Ruta del Plástico: Rapa Nui, la isla de plástico',
      'https://www.nationalgeographicla.com/video/tv/explorer-investigation-la-ruta-del-plastico-rapa-nui-la-isla-de-plastico',
      'Rapa Nui · National Geographic',
    ),
    'video-pbs-rapanui': (
      'Rapa Nui contra toneladas de plástico (en inglés)',
      'https://www.pbs.org/newshour/extra/daily-videos/pristine-rapa-nui-easter-island-battles-tons-of-plastic-pollution',
      'Rapa Nui · PBS NewsHour',
    ),
    'video-mil-kilos': (
      'Mil kilos de basura recolectados en Rapa Nui',
      'https://www.chilevision.cl/noticias/reportajes/cronicas/mil-kilos-de-basura-fueron-recolectados-en-rapa-nui/',
      'Rapa Nui · Chilevisión',
    ),
    'video-reciclar-cumbia': (
      'Reciclar es la cumbia (campaña del Gobierno de Chile)',
      'https://www.eldinamo.cl/pais/2023/09/14/video-reciclar-es-la-cumbia-grupo-red-reversiona-un-clasico-para-campana-del-gobierno/',
      'Cómo reciclar · Campaña nacional',
    ),
  };
  var order = 0;
  videos.forEach(
    (id, v) => batch.set(db.collection('contenido_educativo').doc(id), {
      'tipo': 'video',
      'titulo': v.$1,
      'url': v.$2,
      'etiqueta': v.$3,
      'orden': order++,
    }),
  );
  // Comunidad Umanga: sectores reales de Rapa Nui. Solo se crean los que
  // faltan, para no borrar los puntos que ya sumaron. Se pueden agregar
  // más desde la pestaña Comunidad del panel.
  const sectors = {
    'tahai': 'Tahai',
    'moeroa': 'Moeroa',
    'hanga-roa': 'Hanga Roa',
    'mataveri': 'Mataveri',
    'vai-a-repa': 'Vai a Repa',
    'vinapu': 'Vinapu',
    'orito': 'Orito',
  };
  final sectorDocs = (await db.collection(Col.sectores).get()).docs;
  final existing = sectorDocs.map((d) => d.id).toSet();
  // El sector de ejemplo "Hanga Roa Centro" se reemplaza por "Hanga Roa"
  // solo si todavía no tiene vecinos ni puntos.
  for (final d in sectorDocs.where((d) => d.id == 'hanga-roa-centro')) {
    final data = d.data();
    if ((data['vecinos'] ?? 0) == 0 && (data['puntos'] ?? 0) == 0) {
      batch.delete(d.reference);
    }
  }
  sectors.forEach((id, name) {
    if (!existing.contains(id)) {
      batch.set(db.collection(Col.sectores).doc(id), Sector.newData(name));
    }
  });
  final challenge = db.collection(Col.config).doc('desafio');
  if (!(await challenge.get()).exists) {
    batch.set(challenge, {
      'titulo': Challenge.defaults.title,
      'metaKg': Challenge.defaults.goalKg,
    });
  }
  // Aviso de bienvenida (solo si aún no hay avisos).
  if ((await db.collection(Col.avisos).limit(1).get()).docs.isEmpty) {
    batch.set(db.collection(Col.avisos).doc('bienvenida'), {
      'titulo': '¡Bienvenido/a a Recíclame!',
      'texto':
          'Registra tu reciclaje, suma puntos para tu sector y canjéalos por '
          'recompensas. Aquí verás los avisos de la municipalidad.',
      'tipo': 'informacion',
      'creadoEn': FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
}
