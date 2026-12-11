import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/i18n/lang.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/feedback.dart';
import '../domain/vananga.dart';

/// Traductor externo de la lengua rapanui. Se abre en un navegador dentro
/// de la app; no se usa ninguna API del sitio.
final translatorUrl = Uri.parse('https://traductorrapanui.cl/translator');

/// Vanaŋa: chat de consulta de palabras en rapanui, con sugerencias rápidas.
class VanangaScreen extends ConsumerStatefulWidget {
  const VanangaScreen({super.key});

  @override
  ConsumerState<VanangaScreen> createState() => _VanangaScreenState();
}

class _VanangaScreenState extends ConsumerState<VanangaScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <(bool fromUser, String text)>[];

  bool get _en => ref.read(langProvider) == AppLang.en;

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add((true, text.trim()));
      _messages.add((false, vanangaReply(text, english: _en)));
    });
    _ctrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openTranslator() async {
    final ok = await launchUrl(
      translatorUrl,
      mode: LaunchMode.inAppBrowserView,
    );
    if (!ok && mounted) showSnack(context, 'No se pudo abrir el traductor.');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final greeting = lang.t(
      '¡Iorana! 🌺 Soy Vanaŋa, tu asistente de lengua y cultura rapanui. '
          'Pregúntame cómo saludar, qué significa una palabra (umanga, mana, '
          'honu…) o el vocabulario de la naturaleza.',
      "Iorana! 🌺 I'm Vanaŋa, your Rapa Nui language and culture assistant. "
          'Ask me how to greet, what a word means (umanga, mana, honu…) or '
          'nature vocabulary.',
    );
    final suggestions = lang == AppLang.en
        ? const [
            'How do you say thank you?',
            'Greet me in Rapa Nui',
            'What does honu mean?',
          ]
        : const [
            '¿Cómo se dice gracias?',
            'Salúdame en rapanui',
            '¿Qué significa umanga?',
          ];
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vanaŋa', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              lang.t(
                'Asistente de lengua rapanui',
                'Rapa Nui language assistant',
              ),
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const ValueKey('traductor-academia'),
            tooltip: lang.t('Traductor Rapa Nui', 'Rapa Nui translator'),
            onPressed: _openTranslator,
            icon: const Icon(Icons.g_translate),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                const GlyphBand(
                  color: ReciclameColors.indigo,
                  opacity: 0.18,
                  height: 18,
                ),
                const SizedBox(height: 14),
                _Bubble(text: greeting, fromUser: false),
                for (final (fromUser, text) in _messages)
                  _Bubble(text: text, fromUser: fromUser),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _openTranslator,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(
                      lang.t(
                        '¿Frases completas? Abre el Traductor Rapa Nui',
                        'Full sentences? Open the Rapa Nui translator',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(s),
                      labelStyle: const TextStyle(
                        color: ReciclameColors.indigo,
                      ),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFC7CBF7)),
                      shape: const StadiumBorder(),
                      onPressed: () => _send(s),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          decoration: InputDecoration(
                            hintText: lang.t(
                              'Pregunta sobre la lengua rapanui…',
                              'Ask about the Rapa Nui language…',
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                              borderSide: const BorderSide(
                                color: ReciclameColors.indigo,
                              ),
                            ),
                          ),
                          onSubmitted: _send,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _send(_ctrl.text),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t(
                      'Material de apoyo referencial. La lengua rapanui debe '
                          'aprenderse y validarse con sus hablantes.',
                      'Reference material. The Rapa Nui language should be '
                          'learned from and validated with its speakers.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black45, fontSize: 11),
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.fromUser});

  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(maxWidth: 290),
      decoration: BoxDecoration(
        color: fromUser ? ReciclameColors.indigo : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(fromUser ? 18 : 4),
          bottomRight: Radius.circular(fromUser ? 4 : 18),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(color: fromUser ? Colors.white : null, height: 1.4),
      ),
    );
    if (fromUser) {
      return Align(alignment: Alignment.centerRight, child: bubble);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 34,
          height: 34,
          margin: const EdgeInsets.only(right: 8, bottom: 10),
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: ReciclameColors.indigo,
            shape: BoxShape.circle,
          ),
          child: Image.asset('assets/branding/vananga_moai.png'),
        ),
        Flexible(child: bubble),
      ],
    );
  }
}
