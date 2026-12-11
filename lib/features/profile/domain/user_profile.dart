import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/domain/user_role.dart';
import '../../gamification/domain/gamification.dart';

/// Documento `usuarios/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.points = 0,
    this.lifetimePoints = 0,
    this.totalKg = 0,
    this.recordCount = 0,
    this.kgByMaterial = const {},
    this.sector,
    this.noticesReadUntil,
    this.language = 'es',
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;

  /// Saldo canjeable.
  final int points;
  final int lifetimePoints;
  final double totalKg;
  final int recordCount;
  final Map<String, double> kgByMaterial;
  final String? sector;

  /// Hasta cuándo leyó los avisos de la campanita.
  final DateTime? noticesReadUntil;

  /// Idioma elegido (`es` o `en`).
  final String language;

  UserStats get stats => UserStats(
    lifetimePoints: lifetimePoints,
    totalKg: totalKg,
    recordCount: recordCount,
  );
  Level get level => Level.forPoints(lifetimePoints);

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return UserProfile(
      uid: doc.id,
      name: d['nombre'] as String? ?? '',
      email: d['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == d['rol'],
        orElse: () => UserRole.tourist,
      ),
      points: (d['puntos'] as num?)?.toInt() ?? 0,
      lifetimePoints: (d['puntosHistoricos'] as num?)?.toInt() ?? 0,
      totalKg: (d['kgTotal'] as num?)?.toDouble() ?? 0,
      recordCount: (d['registros'] as num?)?.toInt() ?? 0,
      kgByMaterial: {
        for (final e in ((d['kgPorMaterial'] as Map?) ?? const {}).entries)
          e.key as String: (e.value as num).toDouble(),
      },
      sector: d['sector'] as String?,
      noticesReadUntil: (d['avisosLeidosHasta'] as Timestamp?)?.toDate(),
      language: d['idioma'] as String? ?? 'es',
    );
  }

  /// Datos iniciales al crear la cuenta. Los contadores parten en cero
  /// (las reglas de Firestore lo exigen).
  static Map<String, dynamic> newUserData({
    required String name,
    required String email,
    required UserRole role,
  }) => {
    'nombre': name,
    'email': email,
    'rol': role.name,
    'puntos': 0,
    'puntosHistoricos': 0,
    'kgTotal': 0,
    'registros': 0,
    'kgPorMaterial': <String, double>{},
    'creadoEn': FieldValue.serverTimestamp(),
  };
}
