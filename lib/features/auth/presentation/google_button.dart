import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feedback.dart';
import '../data/auth_repository.dart';

/// "Continuar con Google": inicia sesión y, si la cuenta es nueva, la app
/// pide elegir el perfil. No hace falta crear una cuenta aparte.
class GoogleButton extends ConsumerStatefulWidget {
  const GoogleButton({super.key, this.onDark = false});

  /// Estilo claro sobre fondos oscuros (pantalla de bienvenida).
  final bool onDark;

  @override
  ConsumerState<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends ConsumerState<GoogleButton> {
  bool _busy = false;

  Future<void> _signIn() async {
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e));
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
