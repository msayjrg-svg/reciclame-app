import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/videos_repository.dart';
import '../domain/education_content.dart';

/// Educación ambiental (RF-05): guías, trivias y videos.
class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Aprende y cuida Rapa Nui'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Guías'),
              Tab(text: 'Trivias'),
              Tab(text: 'Videos'),
            ],
          ),
        ),
        body: const TabBarView(children: [_Guides(), _Trivia(), _Videos()]),
      ),
    );
  }
}

class _Guides extends StatelessWidget {
  const _Guides();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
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
                      leading: const Icon(Icons.play_circle_fill, size: 40),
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
