import 'package:flashcards/features/study/domain/entities/study_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1, 10);
  final session = StudySession(id: 's', deckId: 'd', startedAt: start, totalCards: 4);

  test('без ответов процент равен 0', () {
    expect(session.totalAnswers, 0);
    expect(session.knownPercentage, 0);
    expect(session.isCompleted, false);
  });

  test('ответы считаются, процент = known / total * 100', () {
    final s = session
        .withAnswer(known: true)
        .withAnswer(known: true)
        .withAnswer(known: true)
        .withAnswer(known: false);
    expect(s.knownAnswers, 3);
    expect(s.unknownAnswers, 1);
    expect(s.totalAnswers, 4);
    expect(s.knownPercentage, 75);
  });

  test('complete фиксирует время и число освоенных карточек', () {
    final end = DateTime(2026, 1, 1, 10, 5);
    final s = session.withAnswer(known: true).complete(at: end, masteredCards: 2);
    expect(s.isCompleted, true);
    expect(s.completedAt, end);
    expect(s.masteredCards, 2);
    expect(s.knownAnswers, 1);
  });
}
