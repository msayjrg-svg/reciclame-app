import 'package:material_ui/material_ui.dart';

import '../domain/user_role.dart';

/// Selector de perfil RF-01. El funcionario municipal aparece informativo:
/// su cuenta la habilita la municipalidad.
class RolePicker extends StatelessWidget {
  const RolePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final UserRole? selected;
  final ValueChanged<UserRole> onChanged;

  static const icons = {
    UserRole.resident: Icons.home_outlined,
    UserRole.tourist: Icons.luggage_outlined,
    UserRole.municipal: Icons.account_balance_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final role in UserRole.values)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: selected == role ? scheme.primary : Colors.black12,
                width: selected == role ? 2 : 1,
              ),
            ),
            child: ListTile(
              key: ValueKey('perfil-${role.name}'),
              contentPadding: const EdgeInsets.all(14),
              leading: Icon(icons[role], size: 34),
              title: Text(
                role.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                role == UserRole.municipal
                    ? 'Cuentas habilitadas por la Municipalidad de Isla de Pascua. Ingresa con el correo institucional entregado.'
                    : role.description,
              ),
              enabled: role != UserRole.municipal,
              onTap: () => onChanged(role),
            ),
          ),
      ],
    );
  }
}
