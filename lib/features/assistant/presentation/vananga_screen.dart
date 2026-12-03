import 'package:material_ui/material_ui.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/feedback.dart';
import '../domain/vananga.dart';

/// Traductor externo de la lengua rapanui. Se abre en un navegador dentro
/// de la app; no se usa ninguna API del sitio.
final translatorUrl = Uri.parse('https://traductorrapanui.cl/translator');

/// Traductor externo de la lengua rapanui. Se abre en un navegador dentro
/// de la app; no se usa ninguna API del sitio.
final translatorUrl = Uri.parse('https://traductorrapanui.cl/translator');

class VanangaScreen extends StatefulWidget {
  const VanangaScreen({super.key});

  @override
  State<VanangaScreen> createState() => _VanangaScreenState();
}

class _VanangaScreenState extends State<VanangaScreen> {
  final _ctrl = TextEditingController();
  final _messages = <(bool fromUser, String text)>[
    (
      false,
      '¡Iorana! 🌺 Soy Vanaŋa, tu asistente de lengua y cultura rapanui. '
          'Pregúntame cómo saludar o qué significa una palabra.',
    ),
  ];

  static const _suggestions = [
    '¿Cómo se dice gracias?',
    'Salúdame en rapanui',
    '¿Qué significa moana?',
  ];

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add((true, text.trim()));
      _messages.add((false, vanangaReply(text)));
    });
    _ctrl.clear();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Vanaŋa')),
      body: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              key: const ValueKey('traductor-academia'),
              leading: const Icon(Icons.translate),
              title: const Text('Traductor Rapa Nui'),
              subtitle: const Text(
                'Traduce frases completas (requiere conexión)',
              ),
              trailing: const Icon(Icons.open_in_new),
              onTap: () async {
                final ok = await launchUrl(
                  translatorUrl,
                  mode: LaunchMode.inAppBrowserView,
                );
                if (!ok && context.mounted) {
                  showSnack(context, 'No se pudo abrir el traductor.');
                }
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final (fromUser, text) in _messages)
                  Align(
                    alignment: fromUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 300),
                      decoration: BoxDecoration(
                        color: fromUser ? scheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        text,
                        style: TextStyle(color: fromUser ? Colors.white : null),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final s in _suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(s),
                      onPressed: () => _send(s),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Pregunta sobre la lengua rapanui…',
                      ),
                      onSubmitted: _send,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _send(_ctrl.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
