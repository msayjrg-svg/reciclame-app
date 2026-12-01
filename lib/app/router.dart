import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/profile_selection_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/home/presentation/dashboard_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/home/presentation/placeholder_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final role = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      final public = loc == '/' || loc == '/perfil';
      if (role == null) return public ? null : '/';
      if (public) return role.canAdminister ? '/admin' : '/inicio';
      // RBAC: solo funcionarios entran al panel; ellos no usan la app ciudadana.
      if (loc.startsWith('/admin') != role.canAdminister) {
        return role.canAdminister ? '/admin' : '/inicio';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/perfil',
        builder: (_, _) => const ProfileSelectionScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, _) => const PlaceholderScreen(
          title: 'Panel Municipal',
          stage: 'etapa 7',
          showSignOut: true,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          _branch('/inicio', const DashboardScreen()),
          _branch(
            '/mapa',
            const PlaceholderScreen(title: 'Puntos limpios', stage: 'etapa 5'),
          ),
          _branch(
            '/comunidad',
            const PlaceholderScreen(title: 'Comunidad', stage: 'etapa 6'),
          ),
          _branch(
            '/educacion',
            const PlaceholderScreen(
              title: 'Aprende y cuida Rapa Nui',
              stage: 'etapa 5',
            ),
          ),
          _branch(
            '/cuenta',
            const PlaceholderScreen(
              title: 'Perfil',
              stage: 'etapa 1',
              showSignOut: true,
            ),
          ),
        ],
      ),
    ],
  );
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);
