import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/session_controller.dart';
import '../domain/user_role.dart';

/// RF-01: el usuario declara su condición según la Ley N.º 21.070.
class ProfileSelectionScreen extends ConsumerWidget {
  const ProfileSelectionScreen({super.key});

  static const _icons = {
    UserRole.resident: Icons.home_outlined,
    UserRole.tourist: Icons.luggage_outlined,
    UserRole.municipal: Icons.account_balance_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(
              '¿Cuál es tu perfil?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'La app adapta tu experiencia y tus derechos según la Ley N.º 21.070 de residencia en Rapa Nui.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            for (final role in UserRole.values)
              Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ListTile(
                  key: ValueKey('perfil-${role.name}'),
                  contentPadding: const EdgeInsets.all(16),
                  leading: Icon(_icons[role], size: 36),
                  title: Text(
                    role.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(role.description),
                  onTap: () {
                    ref.read(sessionProvider.notifier).selectRole(role);
                    context.go(role.canAdminister ? '/admin' : '/inicio');
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
