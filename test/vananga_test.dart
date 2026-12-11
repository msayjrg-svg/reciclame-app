import 'package:flutter_test/flutter_test.dart';
import 'package:reciclame/features/assistant/domain/vananga.dart';

void main() {
  test('responde gracias con Maururu', () {
    expect(vanangaReply('¿Cómo se dice gracias?'), contains('Maururu'));
  });
  test('ignora tildes y signos', () {
    expect(vanangaReply('QUÉ SIGNIFICA HONU'), contains('Tortuga'));
    expect(vanangaReply('¿Cómo se dice mar?'), contains('Vaikava'));
  });
  test('responde en inglés al turista', () {
    expect(
      vanangaReply('How do you say thank you?', english: true),
      contains('Thank you'),
    );
  });
  test('responde algo útil si no sabe', () {
    expect(vanangaReply('xyz'), contains('aprendiendo'));
  });
}
