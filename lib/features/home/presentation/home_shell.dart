import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/firebase/sync_errors.dart';
import '../../../core/i18n/lang.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';

/// Barra inferior.
/// - Residente: Inicio, Mapa, Comunidad, Educación y Perfil.
/// - Turista: Puntos limpios, Aprende, Vanaŋa y Mi visita.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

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

    final tourist =
        ref.watch(currentProfileProvider).value?.role == UserRole.tourist;
    final lang = ref.watch(langProvider);

    // Cada pestaña apunta a una rama del router (índice) o, para Vanaŋa
    // del turista, a una ruta aparte (-1).
    final tabs = tourist
        ? [
            (
              1,
              Icons.place_outlined,
              lang.t('Puntos limpios', 'Recycling points'),
            ),
            (3, Icons.school_outlined, lang.t('Aprende', 'Learn')),
            (-1, Icons.translate, 'Vanaŋa'),
            (4, Icons.person_outline, lang.t('Mi visita', 'My visit')),
          ]
        : [
            (0, Icons.home_outlined, 'Inicio'),
            (1, Icons.place_outlined, 'Mapa'),
            (2, Icons.groups_outlined, 'Comunidad'),
            (3, Icons.school_outlined, 'Educación'),
            (4, Icons.person_outline, 'Perfil'),
          ];
    final selected = tabs.indexWhere((t) => t.$1 == shell.currentIndex);

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) {
          final branch = tabs[i].$1;
          if (branch < 0) {
            context.push('/vananga');
            return;
          }
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        },
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.$2), label: t.$3),
        ],
      ),
    );
  }
}
