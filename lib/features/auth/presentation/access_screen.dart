import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/widgets/feedback.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';
import 'google_button.dart';
import 'role_picker.dart';

/// Paso 3 del ingreso, según el perfil elegido: iniciar sesión,
/// continuar con Google o crear una cuenta nueva.
class AccessScreen extends ConsumerStatefulWidget {
  const AccessScreen({super.key, required this.role});

  final UserRole role;

  @override
  ConsumerState<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends ConsumerState<AccessScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final color = RolePicker.colors[role]!;
    final auth = ref.read(authRepositoryProvider);
    final municipal = role == UserRole.municipal;
    return Scaffold(
      appBar: AppBar(title: Text(role.label)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color, width: 1.6),
              ),
              child: Row(
                children: [
                  Text(
                    RolePicker.emojis[role]!,
                    style: const TextStyle(fontSize: 36),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      municipal
                          ? 'Ingresa con el correo institucional que te '
                                'entregó la Municipalidad.'
                          : 'Ingresa con tu cuenta, continúa con Google o '
                                'crea una cuenta nueva.',
                      style: const TextStyle(height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const ValueKey('login-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (v) =>
                  (v ?? '').contains('@') ? null : 'Ingresa un correo válido',
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('login-password'),
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (v) =>
                  (v ?? '').isEmpty ? 'Ingresa tu contraseña' : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await auth.sendPasswordReset(_email.text);
                        if (context.mounted) {
                          showSnack(
                            context,
                            'Te enviamos un correo para restablecer la contraseña.',
                          );
                        }
                      }),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            FilledButton(
              key: const ValueKey('ingresar'),
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: _busy
                  ? null
                  : () {
                      if (_form.currentState!.validate()) {
                        _run(
                          () =>
                              auth.signInWithEmail(_email.text, _password.text),
                        );
                      }
                    },
              child: const Text('Iniciar sesión'),
            ),
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('o'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            GoogleButton(role: role),
            const SizedBox(height: 20),
            if (municipal)
              const Text(
                'Las cuentas de funcionario municipal las crea la '
                'Municipalidad de Isla de Pascua. Si aún no tienes una, '
                'solicítala a tu jefatura.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              )
            else
              OutlinedButton(
                key: const ValueKey('crear-cuenta'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: color,
                  side: BorderSide(color: color),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => context.push('/registro?rol=${role.name}'),
                child: Text(
                  '¿Primera vez? Crear cuenta de ${role.label.toLowerCase()}',
                ),
              ),
            const SizedBox(height: 24),
            GlyphBand(color: color, opacity: 0.25, second: true),
          ],
        ),
      ),
    );
  }
}
