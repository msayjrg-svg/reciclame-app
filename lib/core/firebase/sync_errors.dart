import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Errores de escrituras que el servidor rechazó después de guardarse
/// en el teléfono. Antes se ignoraban y el registro desaparecía sin aviso.
class SyncErrors extends Notifier<String?> {
  @override
  String? build() => null;

  void report(String what, Object error) {
    final code = error is FirebaseException ? error.code : error.toString();
    state = code == 'permission-denied'
        ? 'El servidor rechazó $what. Avísale a la municipalidad (permiso denegado).'
        : 'No se pudo guardar $what ($code).';
  }

  void clear() => state = null;
}

final syncErrorsProvider = NotifierProvider<SyncErrors, String?>(
  SyncErrors.new,
);
