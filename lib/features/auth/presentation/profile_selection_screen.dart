import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feedback.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';
import 'role_picker.dart';

/// RF-01 para cuentas nuevas creadas con Google (aún sin perfil).
class ProfileSelectionScreen extends ConsumerStatefulWidget {
  const ProfileSelectionScreen({super.key});

  @override
  ConsumerState<ProfileSelectionScreen> createState() =>
      _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState
    extends ConsumerState<ProfileSelectionScreen> {
  bool _busy = false;

  Future<void> _choose(UserRole role) async {
    final repo = ref.read(authRepositoryProvider);
    final user = repo.currentUser;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      await repo.createProfile(
        uid: user.uid,
        name: user.displayName ?? '',
        email: user.email ?? '',
        role: role,
      );
    } catch (e) {
      if (mounted) {
        showSnack(context, 'No se pudo guardar el perfil. Revisa tu conexión.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            RolePicker(selected: null, onChanged: _busy ? (_) {} : _choose),
            if (_busy) const LinearProgressIndicator(),
            TextButton(
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
              child: const Text('Usar otra cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
