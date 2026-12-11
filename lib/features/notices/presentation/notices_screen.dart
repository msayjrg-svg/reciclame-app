import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/error_view.dart';
import '../../auth/data/auth_repository.dart';
import '../data/notices_repository.dart';

/// Campanita: avisos de la municipalidad para todos (emergencias,
/// información y noticias).
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final readUntil = profile?.noticesReadUntil;
    final fmt = DateFormat("d MMM · HH:mm", 'es');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (profile != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => ref
                    .read(noticesRepositoryProvider)
                    .markAllRead(profile.uid),
                child: const Text('Marcar leídas'),
              ),
            ),
        ],
      ),
      body: notices.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(message: "No se pudieron cargar los avisos.", error: e),
        data: (items) => items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    '🔔\n\nAún no hay avisos. Aquí verás las noticias, '
                    'información y emergencias que publique la municipalidad.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final n in items)
                    _NoticeCard(
                      notice: n,
                      unread:
                          readUntil == null || n.createdAt.isAfter(readUntil),
                      when: fmt.format(n.createdAt),
                    ),
                ],
              ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.unread,
    required this.when,
  });

  final Notice notice;
  final bool unread;
  final String when;

  @override
  Widget build(BuildContext context) {
    final urgent = notice.type == NoticeType.emergencia;
    final accent = urgent ? Colors.red : Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: urgent
            ? Colors.red.shade50
            : unread
            ? const Color(0xFFEEF0FF)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: urgent ? Colors.red.shade200 : const Color(0xFFD5DAFB),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notice.type.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notice.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(notice.text, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 6),
                Text(
                  '${notice.type.label} · $when',
                  style: const TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            ),
          ),
          if (unread)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(left: 8, top: 4),
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
