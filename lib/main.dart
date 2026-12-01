import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase se inicializa en la etapa 1, cuando exista firebase_options.dart
  // (generado con `flutterfire configure`).
  runApp(const ProviderScope(child: ReciclameApp()));
}
