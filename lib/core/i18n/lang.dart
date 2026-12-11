import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/domain/user_role.dart';

/// Idiomas de la app. Por ahora el turista elige entre español e inglés;
/// más adelante se sumarán otros (y el rapanui para el residente).
enum AppLang {
  es('ES', 'Español'),
  en('EN', 'English');

  const AppLang(this.code, this.label);
  final String code;
  final String label;

  /// Devuelve el texto en el idioma elegido.
  String t(String es, String en) => this == AppLang.en ? en : es;
}

/// Idioma del usuario actual (campo `idioma` de su perfil).
final langProvider = Provider<AppLang>((ref) {
  final p = ref.watch(currentProfileProvider).value;
  if (p == null || p.role != UserRole.tourist) return AppLang.es;
  return AppLang.values.firstWhere(
    (l) => l.name == p.language,
    orElse: () => AppLang.es,
  );
});
