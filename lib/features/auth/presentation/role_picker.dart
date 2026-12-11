import 'package:material_ui/material_ui.dart';

import '../domain/user_role.dart';

/// Selector de perfil RF-01. El funcionario municipal aparece informativo:
/// su cuenta la habilita la municipalidad.
class RolePicker extends StatelessWidget {
  const RolePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.allowMunicipal = false,
  });

  /// En la pantalla de ingreso el funcionario sí se puede elegir (para
  /// iniciar sesión); al crear una cuenta, no.
  final bool allowMunicipal;

  final UserRole? selected;
  final ValueChanged<UserRole> onChanged;

  /// Emoji y colores de cada tarjeta, como en el prototipo web.
  static const emojis = {
    UserRole.resident: '🏠',
    UserRole.tourist: '🧳',
    UserRole.municipal: '🏛️',
  };
  static const colors = {
    UserRole.resident: Color(0xFF10B981),
    UserRole.tourist: Color(0xFF0EA5E9),
    UserRole.municipal: Color(0xFF8B5CF6),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final role in UserRole.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _RoleCard(
              key: ValueKey('perfil-${role.name}'),
              emoji: emojis[role]!,
              color: colors[role]!,
              title: role.label,
              text: role == UserRole.municipal && !allowMunicipal
                  ? 'Panel de administración, indicadores y reportes. La cuenta la habilita la Municipalidad de Isla de Pascua.'
                  : role.description,
              selected: selected == role,
              enabled: allowMunicipal || role != UserRole.municipal,
              onTap: () => onChanged(role),
            ),
          ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.emoji,
    required this.color,
    required this.title,
    required this.text,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String emoji;
  final Color color;
  final String title;
  final String text;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.75,
      child: Material(
        color: color.withValues(alpha: selected ? 0.16 : 0.07),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: color, width: selected ? 3 : 1.6),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 34)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(text, style: const TextStyle(height: 1.35)),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
