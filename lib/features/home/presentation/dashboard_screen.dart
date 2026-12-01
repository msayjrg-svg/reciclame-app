import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/connection_banner.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/user_role.dart';

/// Inicio. Los valores son de ejemplo hasta conectar Firestore (etapa 2).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider) ?? UserRole.resident;
    final resident = role == UserRole.resident;
    return Scaffold(
      appBar: AppBar(
        title: const Text('¡Iorana!'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (resident) ...[
            const _PointsCard(points: 0, level: 'Nivel 1 — Aprendiz'),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('Este mes has reciclado'),
                    SizedBox(height: 6),
                    Text(
                      '0 kg',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ] else
            const Card(
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Icon(Icons.luggage_outlined, size: 32),
                title: Text('Bienvenido a Rapa Nui'),
                subtitle: Text(
                  'Encuentra puntos limpios en el mapa y aprende cómo cuidar la isla durante tu visita.',
                ),
              ),
            ),
          const ConnectionBanner(),
          const SizedBox(height: 16),
          if (resident)
            const Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 8,
              children: [
                _QuickAction(Icons.autorenew, 'Registrar\nreciclaje'),
                _QuickAction(Icons.card_giftcard, 'Mis\nrecompensas'),
                _QuickAction(
                  Icons.local_shipping_outlined,
                  'Retiros a\ndomicilio',
                ),
                _QuickAction(Icons.track_changes, 'Mis\nmisiones'),
              ],
            ),
        ],
      ),
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.points, required this.level});

  final int points;
  final String level;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ReciclameColors.indigo,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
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
                    '$points pts',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(level, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          IconButton.filledTonal(onPressed: () {}, icon: Icon(icon)),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
