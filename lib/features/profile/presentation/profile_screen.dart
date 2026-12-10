import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_version.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';
import '../../gamification/domain/gamification.dart';
import '../../recycling/domain/recyclable_material.dart';

/// Mi perfil: datos, nivel, insignias e impacto (RF-07).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(currentProfileProvider).value;
    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final resident = p.role == UserRole.resident;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                p.name.isEmpty ? '?' : p.name[0].toUpperCase(),
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            p.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(p.email, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Center(child: Chip(label: Text(p.role.label))),
          if (resident) ...[
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star),
                    title: Text('${p.points} pts disponibles'),
                    subtitle: Text('${p.lifetimePoints} pts ganados en total'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.trending_up),
                    title: Text('Nivel ${p.level.index + 1}: ${p.level.label}'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text('Insignias', style: Theme.of(context).textTheme.titleMedium),
            for (final b in Insignia.values)
              ListTile(
                leading: Icon(
                  Icons.military_tech,
                  color: b.isUnlocked(p.stats)
                      ? Colors.amber.shade700
                      : Colors.black26,
                ),
                title: Text(b.label),
                subtitle: Text(b.description),
                trailing: b.isUnlocked(p.stats)
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.lock_outline),
              ),
            const SizedBox(height: 12),
            Text('Mi impacto', style: Theme.of(context).textTheme.titleMedium),
            for (final m in RecyclableMaterial.values)
              ListTile(
                dense: true,
                title: Text(m.label),
                trailing: Text(
                  '${(p.kgByMaterial[m.name] ?? 0).toStringAsFixed(1)} kg',
                ),
              ),
          ],
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Vanaŋa: aprende rapanui'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/vananga'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
          const SizedBox(height: 12),
          Text(
            'Versión $appVersion',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
