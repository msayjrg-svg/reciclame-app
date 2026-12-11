import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Se sobrescriben en las pruebas con FakeFirebaseFirestore / MockFirebaseAuth.
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

/// Nombres de colecciones (modelo lógico del documento, sección 4.2.1).
abstract final class Col {
  static const usuarios = 'usuarios';
  static const registros = 'registros_reciclaje';
  static const recompensas = 'recompensas';
  static const canjes = 'canjes';
  static const puntosLimpios = 'puntos_limpios';
  static const retiros = 'solicitudes_retiro';
  static const config = 'config';
  static const sectores = 'sectores';
  static const avisos = 'avisos';
  static const contenido = 'contenido_educativo';
}
