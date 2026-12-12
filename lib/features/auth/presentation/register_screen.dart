import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feedback.dart';
import '../data/auth_repository.dart';
import '../domain/user_role.dart';
import 'google_button.dart';
import 'password_field.dart';
import 'role_picker.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialRole});

  /// Perfil ya elegido en la pantalla anterior.
  final UserRole? initialRole;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  late UserRole? _role = widget.initialRole;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_role == null) {
      showSnack(context, 'Elige si eres residente o turista.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signUpWithEmail(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            role: _role!,
            municipalCode: _code.text,
          );
      // El gestor de contraseñas del teléfono ofrece guardarla.
      TextInput.finishAutofillContext();
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialRole == null
              ? 'Crear cuenta'
              : 'Crear cuenta · ${widget.initialRole!.label}',
        ),
      ),
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    (v ?? '').trim().length < 2 ? 'Ingresa tu nombre' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Correo'),
                validator: (v) =>
                    (v ?? '').contains('@') ? null : 'Ingresa un correo válido',
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _password,
                newPassword: true,
                validator: (v) =>
                    (v ?? '').length < 6 ? 'Mínimo 6 caracteres' : null,
              ),
              if (widget.initialRole == null) ...[
                const SizedBox(height: 24),
                Text(
                  '¿Cuál es tu perfil?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'La app adapta tu experiencia según la Ley N.º 21.070 de residencia en Rapa Nui.',
                ),
                const SizedBox(height: 12),
                RolePicker(
                  selected: _role,
                  onChanged: (r) => setState(() => _role = r),
                ),
              ],
              if (_role == UserRole.municipal) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('codigo-municipal'),
                  controller: _code,
                  decoration: const InputDecoration(
                    labelText: 'Código de funcionario',
                    helperText: 'Lo entrega la Municipalidad de Isla de Pascua',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Ingresa el código de funcionario'
                      : null,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: const Text('Crear cuenta'),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (_role != UserRole.municipal) ...[
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('o, sin crear contraseña'),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 12),
                GoogleButton(role: _role),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
