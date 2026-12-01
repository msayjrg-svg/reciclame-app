import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/application/session_controller.dart';

/// Pantalla provisoria para módulos de etapas posteriores.
class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.stage,
    this.showSignOut = false,
  });

  final String title;
  final String stage;
  final bool showSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, size: 48),
              const SizedBox(height: 12),
              Text('Se construye en la $stage', textAlign: TextAlign.center),
              if (showSignOut) ...[
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () {
                    ref.read(sessionProvider.notifier).signOut();
                    context.go('/');
                  },
                  child: const Text('Cambiar perfil / cerrar sesión'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
