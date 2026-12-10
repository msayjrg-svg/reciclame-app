import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/firebase/sync_errors.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';

/// Barra inferior. Ramas del router: 0 Inicio, 1 Recompensas, 2 Mapa,
/// 3 Educación, 4 Perfil. Recompensas solo se muestra a residentes.
/// (Comunidad/equipos RF-04 queda fuera del mínimo de 2 semanas.)
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _all = [
    NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Inicio'),
    NavigationDestination(
      icon: Icon(Icons.card_giftcard),
      label: 'Recompensas',
    ),
    NavigationDestination(icon: Icon(Icons.place_outlined), label: 'Mapa'),
    NavigationDestination(
      icon: Icon(Icons.school_outlined),
      label: 'Educación',
    ),
    NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Avisa si el servidor rechazó algo guardado sin conexión.
    ref.listen(syncErrorsProvider, (_, message) {
      if (message == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
      );
      ref.read(syncErrorsProvider.notifier).clear();
    });

    final resident =
        ref.watch(currentProfileProvider).value?.role == UserRole.resident;
    final branches = resident ? const [0, 1, 2, 3, 4] : const [0, 2, 3, 4];
    final selected = branches.indexOf(shell.currentIndex);

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (i) {
          final branch = branches[i];
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        },
        destinations: [for (final b in branches) _all[b]],
      ),
    );
  }
}
