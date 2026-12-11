import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feedback.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';

/// "Continuar con Google". Si la cuenta es nueva y ya se eligió el perfil
/// (residente o turista), se crea con ese perfil; si no, la app lo pide.
class GoogleButton extends ConsumerStatefulWidget {
  const GoogleButton({super.key, this.onDark = false, this.role});

  /// Estilo claro sobre fondos oscuros.
  final bool onDark;

  /// Perfil elegido antes de entrar (puede ser null).
  final UserRole? role;

  @override
  ConsumerState<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends ConsumerState<GoogleButton> {
  bool _busy = false;

  Future<void> _signIn() async {
    setState(() => _busy = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.signInWithGoogle();
      final user = repo.currentUser;
      final role = widget.role;
      if (user != null && role != null && !await repo.hasProfile(user.uid)) {
        if (role == UserRole.municipal) {
          // Las cuentas de funcionario las habilita la municipalidad.
          await repo.signOut();
          if (mounted) {
            showSnack(
              context,
              'Esta cuenta de Google aún no está habilitada como funcionario. '
              'Pídela a la Municipalidad.',
            );
          }
        } else {
          await repo.createProfile(
            uid: user.uid,
            name: user.displayName ?? '',
            email: user.email ?? '',
            role: role,
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final msg = authErrorMessage(e);
      if (msg == 'Inicio con Google cancelado.') {
        showSnack(context, msg);
      } else {
        // Diálogo con el detalle: así se puede saber qué falla.
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('No se pudo entrar con Google'),
            content: SelectableText(msg),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const ValueKey('google'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        side: BorderSide(color: widget.onDark ? Colors.white : Colors.black26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: _busy ? null : _signIn,
      icon: _busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.g_mobiledata, size: 30, color: Color(0xFF4285F4)),
      label: const Text('Continuar con Google'),
    );
  }
}
