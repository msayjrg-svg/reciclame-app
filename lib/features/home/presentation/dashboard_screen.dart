import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/connection_banner.dart';
import '../../auth/data/auth_repository.dart';
import '../../community/domain/sector.dart';
import '../../gamification/domain/gamification.dart';
import '../../profile/domain/user_profile.dart';
import '../../recycling/domain/recyclable_material.dart';
import '../../recycling/presentation/history_screen.dart';

/// Inicio del residente, con el diseño del prototipo web: encabezado
/// morado con nivel y campanita, puntos, kilos del mes, accesos de
/// colores y la misión del día.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(profile: profile),
          // La tarjeta de puntos se monta sobre el borde del encabezado.
          Transform.translate(
            offset: const Offset(0, -34),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 70),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PointsCard(points: profile.points),
                  const SizedBox(height: 16),
                  const _MonthCard(),
                  const SizedBox(height: 14),
                  const ConnectionBanner(),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ColorTile(
                          key: const ValueKey('ir-registrar'),
                          icon: Icons.autorenew_rounded,
                          label: 'Registrar\nreciclaje',
                          color: const Color(0xFF10B981),
                          onTap: () => context.push('/inicio/registrar'),
                        ),
                      ),
                      Expanded(
                        child: ColorTile(
                          key: const ValueKey('ir-recompensas'),
                          icon: Icons.card_giftcard_rounded,
                          label: 'Mis\nrecompensas',
                          color: const Color(0xFF8B5CF6),
                          onTap: () => context.push('/inicio/recompensas'),
                        ),
                      ),
                      Expanded(
                        child: ColorTile(
                          icon: Icons.local_shipping_outlined,
                          label: 'Retiros a\ndomicilio',
                          color: const Color(0xFF0EA5E9),
                          onTap: () => context.push('/inicio/retiro'),
                        ),
                      ),
                      Expanded(
                        child: ColorTile(
                          icon: Icons.history_rounded,
                          label: 'Mi\nhistorial',
                          color: const Color(0xFFF59E0B),
                          onTap: () => context.push('/inicio/historial'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _MissionCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final level = profile.level;
    final next = level.next;
    final firstName = profile.name.split(' ').first;
    return HeroHeader(
      bottomPadding: 52,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              RingAvatar(
                text: firstName.isEmpty ? '🙂' : firstName[0].toUpperCase(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Iorana${firstName.isEmpty ? '' : ', $firstName'}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '🏆 Nivel ${level.index + 1} — ${level.label}',
                      style: const TextStyle(color: Color(0xFFFDE68A)),
                    ),
                  ],
                ),
              ),
              const NoticeBell(),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: level.progress(profile.lifetimePoints),
            backgroundColor: Colors.white24,
            color: const Color(0xFF6EE7B7),
            minHeight: 7,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 6),
          Text(
            next == null
                ? '¡Alcanzaste el nivel máximo!'
                : 'Progreso al Nivel ${next.index + 1}: ${next.label} · '
                      'faltan ${next.minPoints - profile.lifetimePoints} pts',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2185),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: ReciclameColors.amber,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tus puntos',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '$points pts',
                  key: const ValueKey('saldo'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.white24,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            onPressed: () => context.push('/inicio/recompensas'),
            child: const Text('Canjear →'),
          ),
        ],
      ),
    );
  }
}

/// Kilos reciclados en el mes en curso (se calcula con el historial).
class _MonthCard extends ConsumerWidget {
  const _MonthCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final records = ref.watch(historyProvider).value ?? const [];
    final kg = records
        .where(
          (r) => r.createdAt.year == now.year && r.createdAt.month == now.month,
        )
        .fold<double>(0, (s, r) => s + r.kg);
    final total = ref.watch(currentProfileProvider).value?.totalKg ?? 0;
    return SoftCard(
      padding: 20,
      child: Column(
        children: [
          Text(
            'Este mes de ${monthNames[now.month - 1]} has reciclado',
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            '${_fmt(kg)} kg',
            key: const ValueKey('kg-mes'),
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.trending_up, size: 16, color: Color(0xFF059669)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  total == 0
                      ? 'Comienza registrando tu primer reciclaje'
                      : '${_fmt(total)} kg reciclados en total',
                  key: const ValueKey('kg-total'),
                  style: const TextStyle(
                    color: Color(0xFF059669),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _fmt(double kg) =>
    kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toStringAsFixed(1);

/// Misión del día: si ya se cumplió hoy, se muestra como lograda.
class _MissionCard extends ConsumerWidget {
  const _MissionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final mission = DailyMission.forDay(now);
    final material = RecyclableMaterial.fromName(mission.material);
    final records = ref.watch(historyProvider).value ?? const [];
    final doneKg = records
        .where(
          (r) =>
              r.material == material &&
              r.createdAt.year == now.year &&
              r.createdAt.month == now.month &&
              r.createdAt.day == now.day,
        )
        .fold<double>(0, (s, r) => s + r.kg);
    final done = doneKg >= mission.kg;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: done
              ? const [Color(0xFF059669), Color(0xFF10B981)]
              : const [Color(0xFF7C3AED), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(
            done ? '🎉' : mission.emoji,
            style: const TextStyle(fontSize: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? '¡Misión del día cumplida!' : 'Misión del día',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Recicla ${_fmt(mission.kg)} kg de '
                  '${material.label.toLowerCase()} '
                  '(${_fmt(doneKg.clamp(0, mission.kg))}/${_fmt(mission.kg)} kg)',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          if (!done)
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 36),
                backgroundColor: Colors.white,
                foregroundColor: ReciclameColors.indigo,
                shape: const StadiumBorder(),
              ),
              onPressed: () =>
                  context.push('/inicio/registrar?material=${material.name}'),
              child: const Text('Ir'),
            ),
        ],
      ),
    );
  }
}
