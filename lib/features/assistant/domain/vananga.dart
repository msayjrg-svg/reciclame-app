/// Vanaŋa, versión básica: responde con un glosario incluido en la app,
/// sin conexión. Queda pendiente ampliarlo con el diccionario rapanui-español
/// de Mario y validar el contenido con hablantes de la lengua rapanui.
library;

class Phrase {
  const Phrase(this.rapanui, this.spanish, this.english, this.keywords);
  final String rapanui;
  final String spanish;
  final String english;

  /// Palabras (en español, inglés o rapanui) que activan la respuesta.
  final List<String> keywords;
}

const phrases = <Phrase>[
  Phrase('Iorana', 'Hola / saludo', 'Hello / greeting', [
    'hola',
    'saludo',
    'salud',
    'iorana',
    'buenos dias',
    'hello',
    'greet',
    'hi ',
  ]),
  Phrase('Maururu', 'Gracias', 'Thank you', [
    'gracias',
    'agradecer',
    'maururu',
    'thank',
  ]),
  Phrase('Pēhē koe?', '¿Cómo estás?', 'How are you?', [
    'como estas',
    'como esta',
    'pehe',
    'how are you',
  ]),
  Phrase('Riva riva', 'Bien, muy bien', 'Good, very good', [
    'bien',
    'riva',
    'good',
  ]),
  Phrase('Vaikava', 'Mar, océano', 'Sea, ocean', [
    ' mar ',
    'oceano',
    'vaikava',
    'sea',
    'ocean',
  ]),
  Phrase('Vai', 'Agua', 'Water', ['agua', 'water', ' vai ']),
  Phrase('Henua', 'Tierra', 'Land', ['tierra', 'henua', 'land']),
  Phrase(
    'Te Pito o te Henua',
    'El ombligo del mundo (nombre tradicional de la isla)',
    'The navel of the world (traditional name of the island)',
    ['ombligo', 'nombre de la isla', 'te pito', 'navel', 'name of the island'],
  ),
  Phrase('Mana', 'Fuerza o energía espiritual', 'Spiritual power or energy', [
    'mana',
    'energia',
    'fuerza',
    'energy',
    'power',
  ]),
  Phrase(
    'Umanga',
    'Trabajo comunitario, ayuda mutua',
    'Community work, mutual help',
    ['umanga', 'comunidad', 'ayuda', 'community', 'help'],
  ),
  Phrase('Honu', 'Tortuga', 'Turtle', ['honu', 'tortuga', 'turtle']),
  Phrase('Ika', 'Pez, pescado', 'Fish', ['ika', 'pez', 'pescado', 'fish']),
  Phrase('Manu', 'Ave, pájaro', 'Bird', ['manu', 'ave', 'pajaro', 'bird']),
  Phrase('Hare', 'Casa', 'House', ['hare', 'casa', 'house', 'home']),
  Phrase(
    'Moai',
    'Estatua de piedra que representa a un ancestro',
    'Stone statue that represents an ancestor',
    ['moai', 'estatua', 'statue'],
  ),
  Phrase(
    'Ahu',
    'Plataforma ceremonial donde se ubican los moai',
    'Ceremonial platform where the moai stand',
    ['ahu', 'plataforma', 'platform'],
  ),
  Phrase('Vānaŋa', 'Conversar, hablar', 'To talk, to converse', [
    'vanaga',
    'vananga',
    'hablar',
    'conversar',
    'talk',
    'speak',
  ]),
];

const _disclaimerEs =
    'Material de apoyo referencial: la lengua rapanui debe aprenderse y validarse con sus hablantes.';
const _disclaimerEn =
    'Reference material only: the Rapa Nui language should be learned from and validated with its speakers.';

String _normalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàā]'), 'a')
    .replaceAll(RegExp('[éèē]'), 'e')
    .replaceAll(RegExp('[íìī]'), 'i')
    .replaceAll(RegExp('[óòō]'), 'o')
    .replaceAll(RegExp('[úùū]'), 'u')
    .replaceAll('ŋ', 'ng')
    .replaceAll(RegExp(r'[¿?¡!.,]'), ' ');

/// Respuesta de Vanaŋa a una pregunta del usuario (en español o inglés).
String vanangaReply(String question, {bool english = false}) {
  // Espacios al inicio y al final para que " vai " calce como palabra.
  final q = ' ${_normalize(question)} ';
  final hits = phrases
      .where((p) => p.keywords.any((k) => q.contains(_normalize(k))))
      .toList();
  if (hits.isEmpty) {
    return english
        ? "I'm still learning 🌺. Ask me about greetings, \"thank you\", "
              '"how are you?" or nature words like sea, turtle or fish.'
        : 'Aún estoy aprendiendo 🌺. Puedo ayudarte con saludos, "gracias", '
              '"¿cómo estás?" y palabras de la naturaleza como mar, tortuga o pez.';
  }
  final lines = [
    for (final p in hits)
      english
          ? '«${p.rapanui}» means: ${p.english}.'
          : '«${p.rapanui}» significa: ${p.spanish}.',
  ];
  return '${lines.join('\n')}\n\n${english ? _disclaimerEn : _disclaimerEs}';
}
