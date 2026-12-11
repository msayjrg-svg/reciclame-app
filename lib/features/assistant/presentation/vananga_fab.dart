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
            // El turista tiene a Vanaŋa en su barra inferior.
            profile.role == UserRole.resident &&
            !_hiddenOn.contains(loc) &&
            !loc.startsWith('/admin');
        if (!visible) return const SizedBox.shrink();
        // Sobre la barra inferior (80) cuando la hay.
        final inShell = !loc.startsWith('/vananga');
        return Positioned(
          right: 16,
          bottom: (inShell ? 88 : 24) + MediaQuery.paddingOf(context).bottom,
          // Material transparente: da estilo de texto correcto fuera del Navigator.
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              label: 'Abrir Vanaŋa',
              button: true,
              child: GestureDetector(
                key: const ValueKey('vananga-fab'),
                onTap: () => router.push('/vananga'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        // Mar de Rapa Nui al atardecer.
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [ReciclameColors.violet, Color(0xFF0E7490)],
                        ),
                        // Anillo rojo del pukao (tocado de escoria volcánica).
                        border: Border.all(
                          color: const Color(0xFFB5543C),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 8,
                            color: Colors.black26,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/branding/vananga_moai.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB5543C),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Vanaŋa',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
