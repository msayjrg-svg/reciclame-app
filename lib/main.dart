import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // RF-08: caché local sin límite para trabajar sin señal.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  await initializeDateFormatting('es');
  // Sin reintentos automáticos: Firestore ya reintenta la conexión, y
  // reintentar un error (p. ej. permiso denegado) dejaba la pantalla
  // cargando para siempre en vez de mostrar el error.
  runApp(ProviderScope(retry: (_, _) => null, child: const ReciclameApp()));
}
