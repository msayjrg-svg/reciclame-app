import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/feedback.dart';
import '../../auth/data/auth_repository.dart';
import '../data/rewards_repository.dart';
import '../domain/reward.dart';

/// Miles con punto, como en Chile: 5.000 pts.
final _nf = NumberFormat.decimalPattern('es');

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
    // El saldo viene del perfil en tiempo real: cada reciclaje registrado
    // lo actualiza y la pantalla recalcula cuánto falta para cada canje.
    final balance = ref.watch(currentProfileProvider).value?.points ?? 0;
    final rewards = ref.watch(activeRewardsProvider);
    final mine = ref.watch(myRedemptionsProvider).value ?? const [];
    final fromDb = rewards.value ?? const <Reward>[];
    // Sin catálogo cargado (o sin conexión) se muestra el catálogo base,
    // de solo lectura, para que la persona vea cuánto le falta.
    final demo = fromDb.isEmpty;
    final items = [...(demo ? defaultRewards : fromDb)]
      ..sort((a, b) => b.cost.compareTo(a.cost));
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catálogo de recompensas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '⭐ ${_nf.format(balance)} pts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: rewards.isLoading && fromDb.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Canjea tus puntos por beneficios reales gestionados por la '
                  'Municipalidad (Ley 20.920).',
                  style: TextStyle(color: Colors.black54, height: 1.35),
                ),
                const SizedBox(height: 12),
                if (demo)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF9C3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Text(
                      '🛠️ Catálogo de muestra: la Municipalidad aún no '
                      'activa los canjes. Igual puedes ver cuántos puntos '
                      'te faltan para cada uno.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF854D0E)),
                    ),
                  ),
                for (final r in items)
                  _RewardCard(
                    reward: r,
                    balance: balance,
                    onRedeem: demo ? null : () => _redeem(context, ref, r),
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
    );
  }
}

/// Tarjeta de una recompensa: emoji, nombre, descripción, costo, barra de
/// avance y "Te faltan X pts" o el botón Canjear cuando alcanza.
class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.reward,
    required this.balance,
    required this.onRedeem,
  });

  final Reward reward;
  final int balance;

  /// Null en el catálogo de muestra (no se puede canjear todavía).
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final r = reward;
    final missing = r.cost - balance;
    final enough = missing <= 0;
    final progress = r.cost == 0 ? 1.0 : (balance / r.cost).clamp(0.0, 1.0);
    return Card(
      key: ValueKey('recompensa-${r.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(
          children: [
            Row(
              children: [
                Text(rewardEmoji(r), style: const TextStyle(fontSize: 38)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_nf.format(r.cost)} pts',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: enough ? ReciclameColors.indigo : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (enough && onRedeem != null)
                  FilledButton(
                    key: ValueKey('canjear-${r.id}'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    onPressed: onRedeem,
                    child: const Text('Canjear'),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      enough
                          ? '¡Alcanza!'
                          : 'Te faltan\n${_nf.format(missing)} pts',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.black54,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Avance hacia este canje.
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: const Color(0xFFE2E8F0),
                color: enough
                    ? const Color(0xFF10B981)
                    : ReciclameColors.indigo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
