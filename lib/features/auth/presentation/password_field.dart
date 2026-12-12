import 'package:material_ui/material_ui.dart';

/// Campo de contraseña con botón de ojo para mostrar u ocultar lo
/// escrito, así la persona puede revisar si se equivocó.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.validator,
    this.newPassword = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  /// true en el registro: el gestor de contraseñas ofrece crear y guardar
  /// una contraseña nueva. false en el ingreso: ofrece la guardada.
  final bool newPassword;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      // Permite que el gestor de contraseñas del teléfono (Google)
      // guarde y rellene la contraseña: "recordar contraseña".
      autofillHints: [
        widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: 'Contraseña',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          key: const ValueKey('ver-contrasena'),
          tooltip: _hidden ? 'Mostrar contraseña' : 'Ocultar contraseña',
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: widget.validator,
    );
  }
}
