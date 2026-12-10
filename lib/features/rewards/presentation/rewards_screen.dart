import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/feedback.dart';
import '../../auth/data/auth_repository.dart';
import '../data/rewards_repository.dart';
import '../domain/reward.dart';

final myRedemptionsProvider = StreamProvider<List<Redemption>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(rewardsRepositoryProvider).watchMyRedemptions(uid);
});

/// Catálogo de recompensas y canje (RF-09, cara ciudadana).
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  Future<void> _redeem(BuildContext context, WidgetRef ref, Reward r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('¿Canjear ${r.name}?'),
        content: Text(
          'Se descontarán ${r.cost} pts. La Municipalidad revisará tu solicitud y te avisará cómo retirarla.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Canjear'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final uid = ref.read(authStateProvider).value!.uid;
    try {
      await ref
          .read(rewardsRepositoryProvider)
          .redeem(uid: uid, rewardId: r.id)
          .timeout(const Duration(seconds: 15));
      if (context.mounted) {
        showSnack(context, 'Canje solicitado. ¡Gracias por reciclar!');
      }
    } on InsufficientPointsException catch (e) {
      if (context.mounted) showSnack(context, 'Te faltan ${e.missing} pts.');
    } catch (_) {
      if (context.mounted) {
        showSnack(
          context,
          'Para canjear necesitas conexión a internet. Intenta de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(currentProfileProvider).value?.points ?? 0;
    final rewards = ref.watch(activeRewardsProvider);
    final mine = ref.watch(myRedemptionsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recompensas'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '⭐ $balance pts',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: rewards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(message: 'No se pudo cargar el catálogo.', error: e),
        data: (items) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Canjea tus puntos por beneficios reales gestionados por la Municipalidad (Ley 20.920).',
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Text(
                'Aún no hay recompensas. La municipalidad debe cargarlas desde su panel (menú ⋮ → Cargar datos iniciales).',
              ),
            for (final r in items)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: const Icon(Icons.redeem, size: 32),
                  title: Text(
                    r.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${r.description}\n${r.cost} pts'),
                  isThreeLine: true,
                  trailing: balance >= r.cost
                      ? FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                          ),
                          onPressed: () => _redeem(context, ref, r),
                          child: const Text('Canjear'),
                        )
                      : Text(
                          'Faltan\n${r.cost - balance} pts',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                ),
              ),
            if (mine.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Mis canjes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final c in mine)
                ListTile(
                  title: Text(c.rewardName),
                  subtitle: Text('${c.cost} pts'),
                  trailing: Chip(label: Text(c.status.label)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
