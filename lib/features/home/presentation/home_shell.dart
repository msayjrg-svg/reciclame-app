import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Barra inferior: Inicio, Mapa, Educación y Perfil.
/// (Comunidad/equipos RF-04 queda fuera del mínimo de 2 semanas.)
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Educación',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
