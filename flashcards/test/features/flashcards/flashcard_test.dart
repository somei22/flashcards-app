import 'package:flashcards/core/utils/math_utils.dart';
import 'package:flashcards/core/utils/validators.dart';
import 'package:flashcards/features/flashcards/domain/entities/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 1, 1);
  final card = Flashcard(
    id: '1',
    deckId: 'd',
    front: 'q',
    back: 'a',
    createdAt: now,
    updatedAt: now,
  );

  group('Flashcard.applyAnswer', () {
    test('«Знаю» увеличивает счётчики', () {
      final r = card.applyAnswer(known: true);
      expect(r.knownCount, 1);
      expect(r.consecutiveKnownCount, 1);
      expect(r.isMastered, false);
    });

    test('три «Знаю» подряд — карточка освоена', () {
      final r = card.applyAnswer(known: true).applyAnswer(known: true).applyAnswer(known: true);
      expect(r.consecutiveKnownCount, 3);
      expect(r.isMastered, true);
    });

    test('«Не знаю» обнуляет серию и снимает освоение', () {
      final mastered = card
          .applyAnswer(known: true)
          .applyAnswer(known: true)
          .applyAnswer(known: true);
      final r = mastered.applyAnswer(known: false);
      expect(r.unknownCount, 1);
      expect(r.consecutiveKnownCount, 0);
      expect(r.isMastered, false);
      expect(r.knownCount, 3);
    });

    test('«Не знаю» на неосвоенной карточке сбрасывает серию', () {
      final r = card.applyAnswer(known: true).applyAnswer(known: true).applyAnswer(known: false);
      expect(r.consecutiveKnownCount, 0);
      expect(r.isMastered, false);
    });
  });

  group('Validators', () {
    test('название колоды', () {
      expect(Validators.deckTitle('  '), isNotNull);
      expect(Validators.deckTitle('a' * 101), isNotNull);
      expect(Validators.deckTitle(' a '), isNull);
    });

    test('сторона карточки: длина считается после trim', () {
      expect(Validators.cardSide(''), isNotNull);
      expect(Validators.cardSide('${'a' * 1000}  '), isNull);
      expect(Validators.cardSide('a' * 1001), isNotNull);
    });
  });

  test('percentage: пустая колода — 0', () {
    expect(percentage(0, 0), 0);
    expect(percentage(1, 4), 25);
  });
}
