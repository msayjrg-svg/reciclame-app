/// Contenido educativo incluido en la app (RF-05). Va dentro de la app para
/// que se pueda leer sin conexión. Los videos se administran en Firestore
/// (`contenido_educativo`) para poder agregar más sin publicar otra versión.
library;

class Guide {
  const Guide(this.title, this.summary, this.steps, {this.tag = 'Básico'});
  final String title;
  final String summary;
  final List<String> steps;
  final String tag;
}

class TriviaQuestion {
  const TriviaQuestion(
    this.question,
    this.options,
    this.answer,
    this.explanation,
  );
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
}

const guides = <Guide>[
  Guide(
    'Cómo reciclar en Rapa Nui',
    'Todo lo que llega a la isla viaja 3.700 km en barco o avión. Lo que no se recicla termina en el relleno sanitario de Orito o en el mar.',
    [
      'Separa en casa: vidrio, plástico, papel/cartón, latas y orgánicos.',
      'Limpia y seca los envases: los restos de comida contaminan todo el lote.',
      'Aplasta botellas, latas y cajas para que ocupen menos espacio.',
      'Lleva tus reciclables a un punto limpio o programa un retiro a domicilio.',
      'Registra tu reciclaje en Recíclame para sumar puntos.',
    ],
  ),
  Guide(
    'Cómo limpiar una lata',
    'Las latas de aluminio se reciclan infinitas veces si llegan limpias.',
    [
      'Vacía completamente la lata.',
      'Enjuágala con un poco de agua (puedes reutilizar el agua de lavar la loza).',
      'Déjala escurrir boca abajo hasta que esté seca.',
      'Aplástala con el pie para reducir su volumen.',
      'Las latas de conserva (atún, duraznos) también sirven: retira restos de aceite o almíbar.',
    ],
  ),
  Guide(
    'Cómo preparar una botella de vidrio',
    'El vidrio es 100 % reciclable, pero se rompe fácil y puede cortar.',
    [
      'Vacía y enjuaga la botella o frasco.',
      'Retira las tapas metálicas o plásticas y recíclalas aparte.',
      'No es necesario quitar las etiquetas de papel.',
      'No mezcles vidrio de ventanas, espejos, ampolletas ni loza: no es el mismo material.',
      'Si se quiebra, envuélvelo en papel de diario y márcalo como "vidrio roto".',
    ],
  ),
  Guide(
    'Cómo preparar los plásticos',
    'Un envase plástico sucio no se recicla, aunque sea del tipo correcto.',
    [
      'Vacía y enjuaga botellas, bidones y potes.',
      'Retira las tapas: suelen ser de otro tipo de plástico.',
      'Aplasta las botellas para ahorrar espacio.',
      'No incluyas plásticos con restos de aceite, pintura o químicos.',
      'Las bolsas y envoltorios de snacks normalmente no se reciclan: evítalos.',
    ],
  ),
  Guide(
    '¿Qué plásticos sirven y cómo reconocerlos?',
    'Busca el triángulo con un número (1 al 7) en la base del envase. El número indica el tipo de plástico.',
    [
      '1 PET: botellas de bebida y agua. Sí se recicla.',
      '2 PEAD (HDPE): bidones, envases de cloro, shampoo y leche. Sí se recicla.',
      '3 PVC: tuberías, algunos blísteres. Normalmente no se recibe.',
      '4 PEBD (LDPE): bolsas y film. Solo si el punto limpio lo indica.',
      '5 PP: potes de yogurt, tapas, envases de comida para llevar. Consulta en tu punto limpio.',
      '6 PS: plumavit y vasos desechables. No se recicla: evítalo.',
      '7 Otros: mezclas de plástico. No se recicla.',
      'Si no tiene número, consulta antes de llevarlo.',
    ],
    tag: 'Plásticos',
  ),
  Guide(
    '¿Qué cartón y papel se recicla?',
    'El papel y el cartón deben estar limpios y secos.',
    [
      'Sí: cajas de cartón corrugado, cartulinas, diarios, revistas, cuadernos y hojas.',
      'Sí: cajas de cereales y de zapatos (aplánalas).',
      'No: cartón con grasa o comida, como las cajas de pizza manchadas.',
      'No: papel higiénico, servilletas ni pañuelos usados.',
      'No: papel plastificado, encerado o metalizado.',
      'Los envases Tetra Pak (leche, jugos) son una mezcla de cartón, plástico y aluminio: consulta si tu punto limpio los recibe.',
    ],
    tag: 'Papel',
  ),
  Guide(
    'Compostaje de orgánicos',
    'Cerca de la mitad de la basura de una casa es orgánica y puede volver a la tierra como compost.',
    [
      'Sí: cáscaras de frutas y verduras, borra de café, bolsas de té, cáscaras de huevo.',
      'Sí: hojas secas, pasto cortado y restos de poda pequeños.',
      'No: carne, pescado, lácteos ni aceite (atraen plagas).',
      'Alterna capas húmedas (restos de cocina) con capas secas (hojas).',
      'También puedes llevarlos al centro de compostaje de Orito.',
    ],
    tag: 'Orgánicos',
  ),
];

const trivia = <TriviaQuestion>[
  TriviaQuestion(
    '¿Qué número de plástico corresponde a las botellas de bebida (PET)?',
    ['1', '3', '6', '7'],
    0,
    'Las botellas de bebida y agua son PET, con el número 1.',
  ),
  TriviaQuestion(
    '¿Qué hay que hacer con una lata antes de reciclarla?',
    ['Nada', 'Enjuagarla y aplastarla', 'Pintarla', 'Quemarla'],
    1,
    'Una lata limpia y aplastada se recicla mejor y ocupa menos espacio.',
  ),
  TriviaQuestion(
    '¿Una caja de pizza con grasa se puede reciclar como cartón?',
    [
      'Sí, siempre',
      'No, la grasa contamina el cartón',
      'Solo si es grande',
      'Solo los martes',
    ],
    1,
    'La grasa impide reciclar la fibra. Corta y recicla solo la parte limpia.',
  ),
  TriviaQuestion(
    '¿Qué plástico NO se recicla y conviene evitar?',
    ['PET (1)', 'PEAD (2)', 'Plumavit / PS (6)', 'Ninguno'],
    2,
    'El plumavit (PS, número 6) prácticamente no se recicla.',
  ),
  TriviaQuestion(
    '¿Cuál de estos residuos sirve para compost?',
    ['Cáscaras de fruta', 'Pilas', 'Vidrio', 'Bolsas plásticas'],
    0,
    'Los restos vegetales se transforman en compost para huertos y jardines.',
  ),
  TriviaQuestion(
    '¿Por qué reciclar es tan importante en Rapa Nui?',
    [
      'Porque es una isla con espacio limitado para residuos',
      'No es importante',
      'Por moda',
      'Para gastar agua',
    ],
    0,
    'La isla tiene un solo relleno sanitario y sacar residuos al continente es caro.',
  ),
  TriviaQuestion(
    '¿Qué se hace con las tapas de las botellas?',
    [
      'Se dejan puestas',
      'Se retiran y se reciclan aparte',
      'Se botan al mar',
      'Se queman',
    ],
    1,
    'Las tapas suelen ser de otro plástico (PP), por eso van separadas.',
  ),
  TriviaQuestion(
    '¿Los espejos y ampolletas van con el vidrio de botellas?',
    [
      'Sí',
      'No, son otro tipo de vidrio',
      'Solo las ampolletas',
      'Solo los espejos',
    ],
    1,
    'Tienen otra composición y contaminan el vidrio de envases.',
  ),
];
