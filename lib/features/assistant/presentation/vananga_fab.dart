import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/lang.dart';
import '../../../core/widgets/draggable_fab.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';

/// Botón flotante de Vanaŋa, visible en todas las pantallas del residente
/// y del turista. Se oculta antes de iniciar sesión, en el panel
/// municipal y dentro del propio chat.
class VanangaFab extends ConsumerWidget {
  const VanangaFab({super.key, required this.router});

  /// Se recibe desde afuera: el botón vive fuera del Navigator.
  final GoRouter router;

  static const _hiddenOn = {
    '/',
    '/ingresar',
    '/registro',
    '/elegir',
    '/perfil',
    '/cargando',
    '/vananga',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    final lang = ref.watch(langProvider);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final config = router.routerDelegate.currentConfiguration;
        final loc = config.isEmpty ? '/' : config.last.matchedLocation;
        final visible =
            profile != null &&
            profile.role != UserRole.municipal &&
            !_hiddenOn.contains(loc) &&
            !loc.startsWith('/acceso') &&
            !loc.startsWith('/admin');
        if (!visible) return const SizedBox.shrink();
        final pad = MediaQuery.paddingOf(context);
        return DraggableFab(
          fabKey: const ValueKey('vananga-fab'),
          semanticsLabel: lang.t(
            'Abrir Vanaŋa. Puedes arrastrarlo.',
            'Open Vanaŋa. You can drag it.',
          ),
          size: const Size(86, 92),
          topInset: pad.top + 4,
          // No tapa la barra de navegación inferior.
          bottomInset: pad.bottom + 84,
          startBottom: 8,
          onTap: () => router.push('/vananga'),
          child: Image.asset(
            'assets/branding/vananga_fab.png',
            fit: BoxFit.contain,
          ),
        );
      },
    );
  }
}
