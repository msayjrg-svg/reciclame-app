import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';

/// Botón flotante de Vanaŋa, visible en todas las pantallas de la app
/// ciudadana (identidad de Recíclame). Se oculta antes de iniciar sesión,
/// en el panel municipal y dentro del propio chat.
class VanangaFab extends ConsumerWidget {
  const VanangaFab({super.key, required this.router});

  final GoRouter router;

  static const _hiddenOn = {
    '/',
    '/ingresar',
    '/registro',
    '/perfil',
    '/cargando',
    '/vananga',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final config = router.routerDelegate.currentConfiguration;
        final loc = config.isEmpty ? '/' : config.last.matchedLocation;
        final visible =
            profile != null &&
            profile.role != UserRole.municipal &&
            !_hiddenOn.contains(loc) &&
            !loc.startsWith('/admin');
        if (!visible) return const SizedBox.shrink();
        // Sobre la barra inferior (80) cuando la hay.
        final inShell = !loc.startsWith('/vananga');
        return Positioned(
          right: 16,
          bottom: (inShell ? 96 : 24) + MediaQuery.paddingOf(context).bottom,
          child: Semantics(
            label: 'Abrir Vanaŋa',
            button: true,
            child: GestureDetector(
              key: const ValueKey('vananga-fab'),
              onTap: () => router.push('/vananga'),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [ReciclameColors.violet, ReciclameColors.indigo],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 8,
                      color: Colors.black26,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
