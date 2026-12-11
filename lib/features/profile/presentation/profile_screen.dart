import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/app_version.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/i18n/lang.dart';
import '../../../core/widgets/brand.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';
import '../../gamification/domain/gamification.dart';
import '../../pickup/presentation/pickup_screen.dart';
import '../../rewards/presentation/rewards_screen.dart';
import '../domain/user_profile.dart';

/// Mi perfil (residente) o Mi visita (turista), con el diseño del prototipo.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(currentProfileProvider).value;
    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final tourist = p.role == UserRole.tourist;
    final lang = ref.watch(langProvider);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          HeroHeader(
            title: tourist ? lang.t('Mi visita', 'My visit') : 'Mi perfil',
            actions: const [NoticeBell()],
            bottomPadding: tourist ? 28 : 52,
            child: Column(
              children: [
                const SizedBox(height: 8),
                RingAvatar(
                  size: 84,
                  text: tourist
                      ? '🧳'
                      : (p.name.isEmpty ? '🙂' : p.name[0].toUpperCase()),
                ),
                const SizedBox(height: 10),
                Text(
                  p.name.isEmpty ? lang.t('Visitante', 'Visitor') : p.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  tourist ? lang.t('Turista', 'Tourist') : p.role.label,
                  style: const TextStyle(color: Colors.white70),
                ),
                if (!tourist) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x55000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '🏆 Nivel ${p.level.index + 1} — ${p.level.label}',
                      style: const TextStyle(
                        color: Color(0xFFFDE68A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (tourist)
            _TouristBody(profile: p, lang: lang)
          else
            Transform.translate(
              offset: const Offset(0, -34),
              child: _ResidentBody(profile: p),
            ),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade600),
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: Text(lang.t('Cerrar sesión', 'Sign out')),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 100),
            child: Text(
              '${lang.t('Versión', 'Version')} $appVersion',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResidentBody extends ConsumerWidget {
  const _ResidentBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = profile;
    final redemptions = ref.watch(myRedemptionsProvider).value?.length ?? 0;
    final pickups = ref.watch(myPickupsProvider).value?.length ?? 0;
    final co2 = co2Avoided(p.kgByMaterial);
    final next = Insignia.values
        .where((b) => !b.isUnlocked(p.stats))
        .firstOrNull;
    final unlocked = Insignia.unlocked(p.stats);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total reciclado',
                  value: '${p.totalKg.toStringAsFixed(1)} kg',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'CO₂ evitado',
                  value: '${co2.toStringAsFixed(1)} kg',
                  valueColor: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎖️ Mis insignias',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 8),
                if (unlocked.isEmpty)
                  const Text(
                    'Aún no tienes insignias: registra tu primer reciclaje '
                    'para desbloquear la primera 🏅',
                    style: TextStyle(color: Colors.black54),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final b in unlocked)
                      _BadgeChip(label: b.label, unlocked: true),
                    if (next != null)
                      _BadgeChip(
                        label: '${next.label}: ${next.description}',
                        unlocked: false,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: 4,
            child: Column(
              children: [
                _MenuItem(
                  Icons.history_rounded,
                  'Historial de actividades',
                  () => context.push('/inicio/historial'),
                ),
                _MenuItem(
                  Icons.card_giftcard_rounded,
                  'Mis recompensas ($redemptions)',
                  () => context.push('/inicio/recompensas'),
                ),
                _MenuItem(
                  Icons.local_shipping_outlined,
                  'Mis retiros agendados ($pickups)',
                  () => context.push('/inicio/retiro'),
                ),
                _MenuItem(
                  Icons.groups_outlined,
                  'Mi sector en la comunidad',
                  () => context.go('/comunidad'),
                ),
                _MenuItem(
                  Icons.settings_outlined,
                  'Configuración',
                  () => _editName(context, ref, p),
                  last: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Configuración: por ahora, cambiar el nombre que se muestra.
Future<void> _editName(
  BuildContext context,
  WidgetRef ref,
  UserProfile p,
) async {
  final ctrl = TextEditingController(text: p.name);
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Configuración'),
      content: TextField(
        controller: ctrl,
        decoration: const InputDecoration(labelText: 'Tu nombre'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
  ctrl.dispose();
  if (name == null || name.isEmpty) return;
  final FirebaseFirestore db = ref.read(firestoreProvider);
  await db.collection(Col.usuarios).doc(p.uid).update({'nombre': name});
}

class _TouristBody extends ConsumerWidget {
  const _TouristBody({required this.profile, required this.lang});

  final UserProfile profile;
  final AppLang lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('🌐 Idioma de la app', '🌐 App language'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final l in AppLang.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        key: ValueKey('idioma-${l.name}'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          final FirebaseFirestore db = ref.read(
                            firestoreProvider,
                          );
                          db.collection(Col.usuarios).doc(profile.uid).update({
                            'idioma': l.name,
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: l == lang
                                ? const Color(0xFFEEF0FF)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: l == lang
                                  ? ReciclameColors.indigo
                                  : Colors.black12,
                              width: l == lang ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                l.code,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                l.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: l == lang
                                      ? ReciclameColors.indigo
                                      : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              lang.t(
                'Pronto: francés, alemán, italiano, japonés y ruso.',
                'Coming soon: French, German, Italian, Japanese and Russian.',
              ),
              style: const TextStyle(color: Colors.black45, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.unlocked});

  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFFEF3C7) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: unlocked ? const Color(0xFFF59E0B) : Colors.black12,
        ),
      ),
      child: Text(
        unlocked ? '🏅 $label' : '🔒 $label',
        style: TextStyle(
          fontSize: 12,
          color: unlocked ? const Color(0xFF92400E) : Colors.black54,
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.icon, this.label, this.onTap, {this.last = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: ReciclameColors.indigo),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right, color: Colors.black26),
          onTap: onTap,
        ),
        if (!last) const Divider(height: 1, indent: 56),
      ],
    );
  }
}
