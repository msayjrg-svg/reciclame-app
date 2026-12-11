import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/i18n/lang.dart';
import '../../../core/widgets/brand.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_role.dart';
import '../data/tips_repository.dart';
import '../data/videos_repository.dart';
import '../domain/education_content.dart';

/// Educación ambiental (RF-05): trivias, videos, tips y guías.
class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    return DefaultTabController(
      length: 4,
      initialIndex: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            lang.t('Aprende y cuida Rapa Nui', 'Learn & care for Rapa Nui'),
          ),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: const Color(0xFF6EE7B7),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: lang.t('Trivias', 'Quizzes')),
              const Tab(text: 'Videos'),
              const Tab(text: 'Tips'),
              Tab(text: lang.t('Guías', 'Guides')),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_Trivia(), _Videos(), _Tips(), _Guides()],
        ),
      ),
    );
  }
}

/// Aviso para quien usa la app en inglés: guías y trivias están en español.
class _SpanishOnlyNote extends ConsumerWidget {
  const _SpanishOnlyNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(langProvider) != AppLang.en) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        'ℹ️ This section is available in Spanish for now.',
        style: TextStyle(color: Colors.black54),
      ),
    );
  }
}

class _Tips extends ConsumerWidget {
  const _Tips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    final tips = ref.watch(tipsProvider).value ?? defaultTips;
    final tourist =
        ref.watch(currentProfileProvider).value?.role == UserRole.tourist;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        for (final t in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SoftCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t(t.title, t.titleEn ?? t.title),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang.t(t.text, t.textEn ?? t.text),
                          style: const TextStyle(
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (tourist)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF7DD3FC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t('🧳 Visitante: reglas clave', '🧳 Visitor: key rules'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0369A1),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lang.t(
                    'Rapa Nui es un territorio insular con capacidad limitada '
                        'para tratar residuos. Llévate lo que traes, usa los '
                        'puntos de reciclaje señalizados y evita los plásticos '
                        'de un solo uso.',
                    'Rapa Nui is an island territory with limited '
                        'waste-treatment capacity. Take back what you bring, '
                        'use the marked recycling points and avoid single-use '
                        'plastics.',
                  ),
                  style: const TextStyle(color: Color(0xFF0C4A6E), height: 1.4),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Guides extends StatelessWidget {
  const _Guides();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      children: [
        const _SpanishOnlyNote(),
        for (final g in guides)
          Card(
            child: ExpansionTile(
              shape: const Border(),
              title: Text(
                g.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(g.tag),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.summary),
                const SizedBox(height: 8),
                for (final s in g.steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(s)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Trivia extends StatefulWidget {
  const _Trivia();

  @override
  State<_Trivia> createState() => _TriviaState();
}

class _TriviaState extends State<_Trivia> {
  int _index = 0;
  int? _chosen;
  int _correct = 0;

  @override
  Widget build(BuildContext context) {
    if (_index >= trivia.length) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
            Text(
              '$_correct de ${trivia.length} correctas',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
              onPressed: () => setState(() {
                _index = 0;
                _correct = 0;
                _chosen = null;
              }),
              child: const Text('Jugar de nuevo'),
            ),
          ],
        ),
      );
    }
    final q = trivia[_index];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SpanishOnlyNote(),
        Text('Pregunta ${_index + 1} de ${trivia.length}'),
        const SizedBox(height: 8),
        Text(q.question, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        for (var i = 0; i < q.options.length; i++)
          Card(
            color: _chosen == null
                ? null
                : i == q.answer
                ? Colors.green.shade100
                : i == _chosen
                ? Colors.red.shade100
                : null,
            child: ListTile(
              title: Text(q.options[i]),
              onTap: _chosen != null
                  ? null
                  : () => setState(() {
                      _chosen = i;
                      if (i == q.answer) _correct++;
                    }),
            ),
          ),
        if (_chosen != null) ...[
          const SizedBox(height: 8),
          Text(q.explanation),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() {
              _index++;
              _chosen = null;
            }),
            child: const Text('Siguiente'),
          ),
        ],
      ],
    );
  }
}

class _Videos extends ConsumerWidget {
  const _Videos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(videosProvider);
    return videos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          const Center(child: Text('Los videos necesitan conexión.')),
      data: (items) => items.isEmpty
          ? const Center(child: Text('Pronto habrá videos aquí.'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final v in items)
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.play_circle_fill,
                        size: 44,
                        color: Color(0xFFEF4444),
                      ),
                      title: Text(v.title),
                      subtitle: v.tag.isEmpty ? null : Text(v.tag),
                      onTap: () => launchUrl(
                        Uri.parse(v.url),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
