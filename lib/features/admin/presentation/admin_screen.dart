import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/widgets/draggable_fab.dart';
import '../../../core/widgets/feedback.dart';
import '../../auth/data/auth_repository.dart';
import '../../education/data/videos_repository.dart';
import '../../pickup/data/pickup_repository.dart';
import '../../pickup/domain/pickup_request.dart';
import '../../rewards/data/rewards_repository.dart';
import '../../rewards/domain/reward.dart';
import '../data/seed_data.dart';
import 'admin_content.dart';
import 'admin_summary.dart';

final _allRedemptions = StreamProvider<List<Redemption>>(
  (ref) => ref.watch(rewardsRepositoryProvider).watchAllRedemptions(),
);
final _allPickups = StreamProvider<List<PickupRequest>>(
  (ref) => ref.watch(pickupRepositoryProvider).watchAll(),
);
final _allRewards = StreamProvider<List<Reward>>(
  (ref) => ref.watch(rewardsRepositoryProvider).watchRewards(onlyActive: false),
);

/// Panel municipal básico (RF-09) dentro de la app.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🏛️ Panel Municipal — Recíclame',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              Text(
                'Ilustre Municipalidad de Isla de Pascua',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'seed') {
                  await loadSeedData(ref.read(firestoreProvider));
                  if (context.mounted) {
                    showSnack(context, 'Datos iniciales cargados.');
                  }
                } else {
                  await ref.read(authRepositoryProvider).signOut();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'seed',
                  child: Text('Cargar datos iniciales'),
                ),
                PopupMenuItem(value: 'logout', child: Text('Cerrar sesión')),
              ],
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Resumen'),
              Tab(text: 'Canjes'),
              Tab(text: 'Retiros'),
              Tab(text: 'Recompensas'),
              Tab(text: 'Difusión'),
              Tab(text: 'Comunidad'),
              Tab(text: 'Tips'),
              Tab(text: 'Videos'),
            ],
          ),
        ),
        // El botón "Enviar difusión" flota sobre todas las pestañas.
        body: const Stack(
          children: [
            TabBarView(
              children: [
                AdminSummary(),
                _Redemptions(),
                _Pickups(),
                _Rewards(),
                AdminNotices(),
                AdminCommunity(),
                AdminTips(),
                _Videos(),
              ],
            ),
            _BroadcastFab(),
          ],
        ),
      ),
    );
  }
}

/// Botón flotante y movible "📣 Enviar difusión", con el degradado
/// naranjo-rojo. Empieza abajo a la izquierda para no tapar los botones
/// "+" de cada pestaña.
class _BroadcastFab extends ConsumerWidget {
  const _BroadcastFab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DraggableFab(
      fabKey: const ValueKey('enviar-difusion'),
      semanticsLabel: 'Enviar difusión. Puedes arrastrarlo.',
      size: const Size(196, 58),
      startLeft: true,
      startBottom: 14,
      onTap: () => showBroadcastDialog(context, ref),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(29),
          gradient: const LinearGradient(
            colors: [Color(0xFFF97316), Color(0xFFEF4444)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55EF4444),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: FittedBox(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('📣', style: TextStyle(fontSize: 26)),
                SizedBox(width: 8),
                Text(
                  'Enviar difusión',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMenu extends StatelessWidget {
  const _StatusMenu({required this.status, required this.onChanged});

  final RequestStatus status;
  final ValueChanged<RequestStatus> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<RequestStatus>(
    onSelected: onChanged,
    itemBuilder: (_) => [
      for (final s in RequestStatus.values)
        PopupMenuItem(value: s, child: Text(s.label)),
    ],
    child: Chip(label: Text(status.label)),
  );
}

class _Redemptions extends ConsumerWidget {
  const _Redemptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_allRedemptions).value ?? const [];
    if (items.isEmpty) {
      return const Center(child: Text('Sin solicitudes de canje.'));
    }
    return ListView(
      children: [
        for (final r in items)
          ListTile(
            title: Text(r.rewardName),
            subtitle: Text('${r.userName ?? r.uid} · ${r.cost} pts'),
            trailing: _StatusMenu(
              status: r.status,
              onChanged: (s) =>
                  ref.read(rewardsRepositoryProvider).setStatus(r, s),
            ),
          ),
      ],
    );
  }
}

class _Pickups extends ConsumerWidget {
  const _Pickups();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_allPickups).value ?? const [];
    final fmt = DateFormat('EEE d MMM', 'es');
    if (items.isEmpty) {
      return const Center(child: Text('Sin solicitudes de retiro.'));
    }
    return ListView(
      children: [
        for (final p in items)
          ListTile(
            title: Text('${fmt.format(p.date)} · ${p.slot}'),
            subtitle: Text(
              '${p.userName ?? ''}\n${p.address} · ${p.type.label}'
              '${p.notes.isEmpty ? '' : '\n${p.notes}'}',
            ),
            isThreeLine: true,
            trailing: _StatusMenu(
              status: p.status,
              onChanged: (s) =>
                  ref.read(pickupRepositoryProvider).setStatus(p.id, s),
            ),
          ),
      ],
    );
  }
}

class _Rewards extends ConsumerWidget {
  const _Rewards();

  Future<void> _edit(BuildContext context, WidgetRef ref, Reward? r) async {
    final name = TextEditingController(text: r?.name);
    final desc = TextEditingController(text: r?.description);
    final cost = TextEditingController(text: r?.cost.toString());
    var active = r?.active ?? true;
    final saved = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(r == null ? 'Nueva recompensa' : 'Editar recompensa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: desc,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                controller: cost,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Costo en puntos'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Disponible'),
                value: active,
                onChanged: (v) => set(() => active = v),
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
      ),
    );
    final parsed = int.tryParse(cost.text);
    if (saved == true &&
        name.text.trim().isNotEmpty &&
        parsed != null &&
        parsed > 0) {
      await ref
          .read(rewardsRepositoryProvider)
          .saveReward(
            Reward(
              id: r?.id ?? '',
              name: name.text.trim(),
              description: desc.text.trim(),
              cost: parsed,
              active: active,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_allRewards).value ?? const [];
    return Scaffold(
      body: ListView(
        children: [
          for (final r in items)
            ListTile(
              title: Text(r.name),
              subtitle: Text(
                '${r.cost} pts${r.active ? '' : ' · no disponible'}',
              ),
              trailing: const Icon(Icons.edit),
              onTap: () => _edit(context, ref, r),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, ref, null),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Videos de la sección Educación: agregar enlaces (YouTube u otros) y quitar.
class _Videos extends ConsumerWidget {
  const _Videos();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final title = TextEditingController();
    final url = TextEditingController();
    final tag = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Agregar video'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Enlace',
                hintText: 'https://youtu.be/...',
              ),
            ),
            TextField(
              controller: tag,
              decoration: const InputDecoration(labelText: 'Tema (opcional)'),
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
    final link = url.text.trim();
    if (ok == true &&
        title.text.trim().isNotEmpty &&
        (Uri.tryParse(link)?.hasScheme ?? false)) {
      await ref
          .read(videosAdminProvider)
          .add(title: title.text.trim(), url: link, tag: tag.text.trim());
    } else if (ok == true && context.mounted) {
      showSnack(
        context,
        'Revisa el título y que el enlace empiece con https://',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(videosProvider).value ?? const [];
    return Scaffold(
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aún no hay videos propios: la app muestra los 5 videos '
                  'sugeridos. Agrega uno con + para reemplazarlos.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              children: [
                for (final v in items)
                  ListTile(
                    leading: const Icon(Icons.play_circle_outline),
                    title: Text(v.title),
                    subtitle: Text(
                      v.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          ref.read(videosAdminProvider).delete(v.id),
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
