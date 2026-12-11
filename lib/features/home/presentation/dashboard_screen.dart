import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/connection_banner.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';
import '../../gamification/domain/gamification.dart';
import '../../profile/domain/user_profile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final firstName = profile.name.split(' ').first;
    return Scaffold(
      appBar: AppBar(
        title: Text('¡Iorana${firstName.isEmpty ? '' : ', $firstName'}!'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: profile.role == UserRole.resident
            ? _resident(context, profile)
            : _tourist(context),
      ),
    );
  }

  List<Widget> _resident(BuildContext context, UserProfile p) => [
    _PointsCard(profile: p),
    const SizedBox(height: 12),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Has reciclado en total'),
            const SizedBox(height: 6),
            Text(
              '${p.totalKg.toStringAsFixed(1)} kg',
              key: const ValueKey('kg-total'),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              '${p.recordCount} registros',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 12),
    const ConnectionBanner(),
    const SizedBox(height: 16),
    Wrap(
      alignment: WrapAlignment.spaceAround,
      spacing: 8,
      runSpacing: 8,
      children: [
        _QuickAction(
          Icons.autorenew,
          'Registrar\nreciclaje',
          () => context.push('/inicio/registrar'),
          key: const ValueKey('ir-registrar'),
        ),
        _QuickAction(
          Icons.card_giftcard,
          'Recompensas',
          () => context.push('/inicio/recompensas'),
        ),
        _QuickAction(
          Icons.local_shipping_outlined,
          'Retiro a\ndomicilio',
          () => context.push('/inicio/retiro'),
        ),
        _QuickAction(
          Icons.history,
          'Historial',
          () => context.push('/inicio/historial'),
        ),
      ],
    ),
    const SizedBox(height: 16),
    Card(
      color: ReciclameColors.violet,
      child: ListTile(
        leading: const Icon(Icons.auto_awesome, color: Colors.amber),
        title: const Text(
          'Aprende a reciclar mejor',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        subtitle: const Text(
          'Guías rápidas, trivias y videos',
          style: TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white),
        onTap: () => context.go('/educacion'),
      ),
    ),
  ];

  List<Widget> _tourist(BuildContext context) => [
    const Card(
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Icon(Icons.luggage_outlined, size: 32),
        title: Text('Bienvenido a Rapa Nui'),
        subtitle: Text(
          'La isla no tiene dónde esconder la basura. Ayúdanos llevando tus residuos a un punto limpio.',
        ),
      ),
    ),
    const SizedBox(height: 12),
    FilledButton.icon(
      onPressed: () => context.go('/mapa'),
      icon: const Icon(Icons.place),
      label: const Text('Ver puntos de reciclaje cercanos'),
    ),
    const SizedBox(height: 12),
    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      onPressed: () => context.go('/educacion'),
      icon: const Icon(Icons.school_outlined),
      label: const Text('Cómo reciclar en la isla'),
    ),
    const SizedBox(height: 12),
    const ConnectionBanner(),
  ];
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final level = profile.level;
    final next = level.next;
    final badges = Insignia.unlocked(profile.stats);
    return Card(
      color: ReciclameColors.indigo,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: ReciclameColors.amber,
                  child: Icon(Icons.star, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${profile.points} pts',
                        key: const ValueKey('saldo'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Nivel ${level.index + 1} — ${level.label}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: level.progress(profile.lifetimePoints),
              backgroundColor: Colors.white24,
              color: ReciclameColors.amber,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 6),
            Text(
              next == null
                  ? '¡Alcanzaste el nivel máximo!'
                  : 'Te faltan ${next.minPoints - profile.lifetimePoints} pts para ${next.label}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            if (badges.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  for (final b in badges)
                    Chip(
                      avatar: const Icon(Icons.military_tech, size: 18),
                      label: Text(b.label),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap, {super.key});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            IconButton.filledTonal(onPressed: onTap, icon: Icon(icon)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
