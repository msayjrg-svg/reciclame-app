import 'package:cloud_firestore/cloud_firestore.dart';

/// Clave del mes en formato `AAAA-MM`, usada para el desafío mensual.
String monthKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}';

const monthNames = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', //
  'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

/// Documento `sectores/{id}`: un barrio o sector de la isla (RF-04).
/// Sus puntos son la suma de los reciclajes de sus vecinos.
class Sector {
  const Sector({
    required this.id,
    required this.name,
    this.points = 0,
    this.kg = 0,
    this.neighbors = 0,
    this.kgByMonth = const {},
  });

  final String id;
  final String name;
  final int points;
  final double kg;
  final int neighbors;
  final Map<String, double> kgByMonth;

  double kgInMonth(String key) => kgByMonth[key] ?? 0;

  factory Sector.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Sector(
      id: doc.id,
      name: d['nombre'] as String? ?? doc.id,
      points: (d['puntos'] as num?)?.toInt() ?? 0,
      kg: (d['kg'] as num?)?.toDouble() ?? 0,
      neighbors: (d['vecinos'] as num?)?.toInt() ?? 0,
      kgByMonth: {
        for (final e in ((d['kgMes'] as Map?) ?? const {}).entries)
          e.key as String: (e.value as num).toDouble(),
      },
    );
  }

  /// Datos de un sector nuevo (todo en cero).
  static Map<String, dynamic> newData(String name) => {
    'nombre': name,
    'puntos': 0,
    'kg': 0,
    'vecinos': 0,
    'kgMes': <String, double>{},
  };
}

/// Desafío comunitario del mes (`config/desafio`), editable por el municipio.
class Challenge {
  const Challenge({required this.goalKg, required this.title});

  final double goalKg;
  final String title;

  static const defaults = Challenge(
    goalKg: 2000,
    title: '¡Meta de la isla: 2.000 kg reciclados! 🏝️',
  );

  factory Challenge.fromMap(Map<String, dynamic>? d) => d == null
      ? defaults
      : Challenge(
          goalKg: (d['metaKg'] as num?)?.toDouble() ?? defaults.goalKg,
          title: d['titulo'] as String? ?? defaults.title,
        );
}
