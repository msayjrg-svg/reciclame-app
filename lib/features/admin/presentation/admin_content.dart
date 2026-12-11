import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/feedback.dart';
import '../../community/data/community_repository.dart';
import '../../community/domain/sector.dart';
import '../../education/data/tips_repository.dart';
import '../../notices/data/notices_repository.dart';

/// Pestañas del panel municipal para avisos, tips y comunidad.

/// Mensaje de difusión: llega a la campanita de todos los usuarios.
Future<void> showBroadcastDialog(BuildContext context, WidgetRef ref) async {
  final title = TextEditingController();
  final text = TextEditingController();
  var type = NoticeType.informacion;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: const Text('📣 Enviar difusión a todos'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  for (final t in NoticeType.values)
                    ChoiceChip(
                      label: Text('${t.emoji} ${t.label}'),
                      selected: type == t,
                      onSelected: (_) => setState(() => type = t),
                    ),
                ],
              ),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              TextField(
                controller: text,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Mensaje'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    ),
  );
  if (ok == true && title.text.trim().isNotEmpty) {
    await ref
        .read(noticesRepositoryProvider)
        .publish(title: title.text.trim(), text: text.text.trim(), type: type);
    if (context.mounted) {
      showSnack(context, 'Difusión enviada: todos la verán en la campanita.');
    }
  }
}

/// Pestaña Difusión: mensajes enviados y botón para enviar otro.
class AdminNotices extends ConsumerWidget {
  const AdminNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(noticesProvider).value ?? const [];
    final fmt = DateFormat('d MMM HH:mm', 'es');
    return Scaffold(
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aún no hay mensajes. Con "Enviar difusión" mandas un aviso '
                  'que todos los usuarios ven en la campanita (emergencias, '
                  'información o noticias).',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              children: [
                for (final n in items)
                  ListTile(
                    leading: Text(
                      n.type.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    title: Text(n.title),
                    subtitle: Text(
                      '${fmt.format(n.createdAt)} · ${n.text}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          ref.read(noticesRepositoryProvider).delete(n.id),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('nuevo-aviso'),
        onPressed: () => showBroadcastDialog(context, ref),
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Enviar difusión'),
      ),
    );
  }
}

class AdminTips extends ConsumerWidget {
  const AdminTips({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final emoji = TextEditingController(text: '💡');
    final title = TextEditingController();
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nuevo tip'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emoji,
                decoration: const InputDecoration(labelText: 'Emoji'),
              ),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              TextField(
                controller: text,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true && title.text.trim().isNotEmpty) {
      await ref
          .read(tipsAdminProvider)
          .add(
            emoji: emoji.text.trim(),
            title: title.text.trim(),
            text: text.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(tipsProvider).value ?? defaultTips;
    final usingDefaults = items.every((t) => t.id.isEmpty);
    return Scaffold(
      body: ListView(
        children: [
          if (usingDefaults)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Se muestran los tips de ejemplo. Al agregar el primero con +, '
                'la app mostrará solo los tips del municipio.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          for (final t in items)
            ListTile(
              leading: Text(t.emoji, style: const TextStyle(fontSize: 26)),
              title: Text(t.title),
              subtitle: Text(
                t.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: t.id.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref.read(tipsAdminProvider).delete(t.id),
                    ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AdminCommunity extends ConsumerWidget {
  const AdminCommunity({super.key});

  Future<void> _editChallenge(
    BuildContext context,
    WidgetRef ref,
    Challenge current,
  ) async {
    final title = TextEditingController(text: current.title);
    final goal = TextEditingController(text: current.goalKg.round().toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Desafío del mes'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: goal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Meta (kg)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final kg = double.tryParse(goal.text.trim());
    if (ok == true && kg != null && kg > 0) {
      await ref
          .read(communityRepositoryProvider)
          .saveChallenge(Challenge(goalKg: kg, title: title.text.trim()));
    }
  }

  Future<void> _addSector(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nuevo sector'),
        content: TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Nombre (junta de vecinos, cooperativa, barrio)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await ref.read(communityRepositoryProvider).addSector(name.text.trim());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectors = ref.watch(sectorsProvider).value ?? const [];
    final challenge = ref.watch(challengeProvider).value ?? Challenge.defaults;
    return Scaffold(
      body: ListView(
        children: [
          ListTile(
            leading: const Text('🏝️', style: TextStyle(fontSize: 26)),
            title: Text(challenge.title),
            subtitle: Text('Meta del mes: ${challenge.goalKg.round()} kg'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _editChallenge(context, ref, challenge),
          ),
          const Divider(),
          for (final s in sectors)
            ListTile(
              leading: const Text('🏘️', style: TextStyle(fontSize: 22)),
              title: Text(s.name),
              subtitle: Text(
                '${s.neighbors} vecinos · ${s.kg.toStringAsFixed(1)} kg',
              ),
              trailing: Text('${s.points} pts'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addSector(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
