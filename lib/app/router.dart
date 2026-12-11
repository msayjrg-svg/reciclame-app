import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/admin/presentation/admin_screen.dart';
import '../features/assistant/presentation/vananga_screen.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/domain/user_role.dart';
import '../features/auth/presentation/access_screen.dart';
import '../features/auth/presentation/choose_role_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/profile_selection_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/community/presentation/community_screen.dart';
import '../features/education/presentation/education_screen.dart';
import '../features/home/presentation/dashboard_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/map/presentation/map_screen.dart';
import '../features/notices/presentation/notices_screen.dart';
import '../features/pickup/presentation/pickup_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/recycling/domain/recyclable_material.dart';
import '../features/recycling/presentation/history_screen.dart';
import '../features/recycling/presentation/register_recycling_screen.dart';
import '../features/rewards/presentation/rewards_screen.dart';

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Rutas con control de acceso por perfil (RBAC).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(currentProfileProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  const publicRoutes = {'/', '/elegir', '/ingresar', '/registro'};
  bool isPublic(String loc) =>
      publicRoutes.contains(loc) || loc.startsWith('/acceso/');
  const residentOnly = [
    '/inicio/registrar',
    '/inicio/historial',
    '/inicio/recompensas',
    '/inicio/retiro',
  ];

  return GoRouter(
    initialLocation: '/cargando',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final profile = ref.read(currentProfileProvider);
      final loc = state.matchedLocation;
      if (auth.isLoading) return loc == '/cargando' ? null : '/cargando';
      if (auth.value == null) return isPublic(loc) ? null : '/';
      if (profile.isLoading && !profile.hasValue) {
        return loc == '/cargando' ? null : '/cargando';
      }
      final p = profile.value;
      if (p == null) return loc == '/perfil' ? null : '/perfil';
      final home = switch (p.role) {
        UserRole.municipal => '/admin',
        UserRole.tourist => '/mapa',
        UserRole.resident => '/inicio',
      };
      if (isPublic(loc) || loc == '/perfil' || loc == '/cargando') {
        return home;
      }
      if (loc.startsWith('/admin') != (p.role == UserRole.municipal)) {
        return home;
      }
      // El turista no tiene Inicio ni Comunidad: parte en el mapa.
      if (p.role == UserRole.tourist &&
          (loc.startsWith('/inicio') || loc.startsWith('/comunidad'))) {
        return home;
      }
      if (p.role != UserRole.resident && residentOnly.any(loc.startsWith)) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/cargando', builder: (_, _) => const _Splash()),
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/ingresar', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/elegir', builder: (_, _) => const ChooseRoleScreen()),
      GoRoute(
        path: '/acceso/:rol',
        builder: (_, state) => AccessScreen(
          role: UserRole.values.firstWhere(
            (r) => r.name == state.pathParameters['rol'],
            orElse: () => UserRole.resident,
          ),
        ),
      ),
      GoRoute(
        path: '/registro',
        builder: (_, state) => RegisterScreen(
          initialRole: UserRole.values
              .where(
                (r) =>
                    r != UserRole.municipal &&
                    r.name == state.uri.queryParameters['rol'],
              )
              .firstOrNull,
        ),
      ),
      GoRoute(
        path: '/perfil',
        builder: (_, _) => const ProfileSelectionScreen(),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminScreen()),
      GoRoute(path: '/vananga', builder: (_, _) => const VanangaScreen()),
      GoRoute(path: '/avisos', builder: (_, _) => const NoticesScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inicio',
                builder: (_, _) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'registrar',
                    builder: (_, state) => RegisterRecyclingScreen(
                      initialMaterial: RecyclableMaterial.values
                          .where(
                            (m) =>
                                m.name == state.uri.queryParameters['material'],
                          )
                          .firstOrNull,
                    ),
                  ),
                  GoRoute(
                    path: 'historial',
                    builder: (_, _) => const HistoryScreen(),
                  ),
                  GoRoute(
                    path: 'recompensas',
                    builder: (_, _) => const RewardsScreen(),
                  ),
                  GoRoute(
                    path: 'retiro',
                    builder: (_, _) => const PickupScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/mapa', builder: (_, _) => const MapScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/comunidad',
                builder: (_, _) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/educacion',
                builder: (_, _) => const EducationScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cuenta',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
