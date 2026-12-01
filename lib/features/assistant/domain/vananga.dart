/// Vanaŋa, versión básica: responde con un glosario incluido en la app,
/// sin conexión. Queda pendiente afinarlo (posible IA) y validar el
/// contenido con hablantes de la lengua rapanui.
library;

class Phrase {
  const Phrase(this.rapanui, this.spanish, this.keywords);
  final String rapanui;
  final String spanish;
  final List<String> keywords;
}

const phrases = <Phrase>[
  Phrase('Iorana', 'Hola / saludo', [
    'hola',
    'saludo',
    'saludar',
    'iorana',
    'buenos dias',
  ]),
  Phrase('Maururu', 'Gracias', ['gracias', 'agradecer', 'maururu']),
  Phrase('Pēhē koe?', '¿Cómo estás?', ['como estas', 'como esta', 'pehe']),
  Phrase('Riva riva', 'Bien, muy bien', ['bien', 'riva']),
  Phrase('Moana', 'Océano, mar', ['mar', 'oceano', 'moana']),
  Phrase('Henua', 'Tierra', ['tierra', 'henua', 'isla']),
  Phrase(
    'Te Pito o te Henua',
    'El ombligo del mundo (nombre tradicional de la isla)',
    ['ombligo', 'nombre de la isla', 'te pito'],
  ),
  Phrase('Mana', 'Fuerza o energía espiritual', ['mana', 'energia', 'fuerza']),
];

const _disclaimer =
    'Material de apoyo referencial: la lengua rapanui debe aprenderse y validarse con sus hablantes.';

String _normalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàā]'), 'a')
    .replaceAll(RegExp('[éèē]'), 'e')
    .replaceAll(RegExp('[íìī]'), 'i')
    .replaceAll(RegExp('[óòō]'), 'o')
    .replaceAll(RegExp('[úùū]'), 'u')
    .replaceAll(RegExp(r'[¿?¡!.,]'), '');

/// Respuesta de Vanaŋa a una pregunta del usuario.
String vanangaReply(String question) {
  final q = _normalize(question);
  final hits = phrases
      .where((p) => p.keywords.any((k) => q.contains(_normalize(k))))
      .toList();
  if (hits.isEmpty) {
    return 'Aún estoy aprendiendo 🌺. Puedo ayudarte con saludos, "gracias", '
        '"¿cómo estás?" y palabras de la naturaleza como mar o tierra.';
  }
  return '${[for (final p in hits) '«${p.rapanui}» significa: ${p.spanish}.'].join('\n')}\n\n$_disclaimer';
}
