import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/error_view.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';
import '../data/community_repository.dart';
import '../domain/sector.dart';

/// Comunidad · Umanga (RF-04): cada sector de la isla (juntas de vecinos,
/// cooperativas) suma con el reciclaje de sus vecinos.
class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectors = ref.watch(sectorsProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final challenge = ref.watch(challengeProvider).value ?? Challenge.defaults;
    final now = DateTime.now();
    final month = monthKey(now);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const HeroHeader(
            title: 'Comunidad · Umanga',
            bottomPadding: 18,
            child: Text(
              'Yo te ayudo, tú me ayudas, ayudamos a otro',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: sectors.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => ErrorView(
                message: 'No se pudo cargar la comunidad.',
                error: e,
              ),
              data: (items) {
                final monthKg = items.fold<double>(
                  0,
                  (s, x) => s + x.kgInMonth(month),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ChallengeCard(
                      challenge: challenge,
                      monthName: monthNames[now.month - 1],
                      kg: monthKg,
                      daysLeft:
                          DateTime(now.year, now.month + 1, 0).day - now.day,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Ranking de sectores',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (items.isEmpty)
                      const SoftCard(
                        child: Text(
                          'Aún no hay sectores. La municipalidad los carga '
                          'desde su panel con "Cargar datos iniciales".',
                        ),
                      ),
                    for (var i = 0; i < items.length; i++)
                      _SectorTile(
                        position: i + 1,
                        sector: items[i],
                        mine: items[i].id == profile?.sector,
                      ),
                    const SizedBox(height: 8),
                    if (profile?.role == UserRole.resident && items.isNotEmpty)
                      _JoinButton(
                        sectors: items,
                        current: profile!.sector,
                        onJoin: (id) => ref
                            .read(communityRepositoryProvider)
                            .join(
                              uid: profile.uid,
                              sectorId: id,
                              from: profile.sector,
                            ),
                      ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tus puntos individuales también suman al puntaje '
                      'colectivo de tu sector.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black45, fontSize: 12),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.monthName,
    required this.kg,
    required this.daysLeft,
  });

  final Challenge challenge;
  final String monthName;
  final double kg;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final missing = (challenge.goalKg - kg).clamp(0, challenge.goalKg);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4338CA), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Desafío comunitario de $monthName',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            challenge.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (kg / challenge.goalKg).clamp(0, 1),
            backgroundColor: Colors.white24,
            color: const Color(0xFF34D399),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 6),
          Text(
            missing == 0
                ? '¡Meta cumplida! ${kg.round()} kg reciclados'
                : '${kg.round()} / ${challenge.goalKg.round()} kg · '
                      'faltan $daysLeft días',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SectorTile extends StatelessWidget {
  const _SectorTile({
    required this.position,
    required this.sector,
    required this.mine,
  });

  final int position;
  final Sector sector;
  final bool mine;

  static const _medals = ['🥇', '🥈', '🥉'];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFEEF0FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: mine ? const Color(0xFF8B93F5) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              position <= 3 ? _medals[position - 1] : '$position°',
              style: TextStyle(
                fontSize: position <= 3 ? 24 : 16,
                color: Colors.black45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      'Sector ${sector.name}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (mine)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ReciclameColors.indigo,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Tu equipo',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
                Text(
                  '${sector.neighbors} vecinos activos',
                  style: const TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${sector.points} pts',
            style: const TextStyle(
              color: ReciclameColors.indigo,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinButton extends StatelessWidget {
  const _JoinButton({
    required this.sectors,
    required this.current,
    required this.onJoin,
  });

  final List<Sector> sectors;
  final String? current;
  final ValueChanged<String> onJoin;

  @override
  Widget build(BuildContext context) {
    final mine = sectors.where((s) => s.id == current).firstOrNull;
    return OutlinedButton(
      key: const ValueKey('unirse-sector'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () async {
        final id = await showModalBottomSheet<String>(
          context: context,
          builder: (_) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                const ListTile(
                  title: Text(
                    '¿A qué sector perteneces?',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                for (final s in sectors)
                  ListTile(
                    leading: const Text('🏘️', style: TextStyle(fontSize: 22)),
                    title: Text(s.name),
                    trailing: s.id == current
                        ? const Icon(Icons.check, color: Colors.green)
                        : null,
                    onTap: () => Navigator.pop(context, s.id),
                  ),
              ],
            ),
          ),
        );
        if (id != null) onJoin(id);
      },
      child: Text(
        mine == null
            ? '🤝 Únete a tu sector'
            : '✓ Eres parte de ${mine.name} · cambiar',
      ),
    );
  }
}
