import 'package:flashcards/core/errors/app_exception.dart';
import 'package:flashcards/core/strings/app_strings.dart';
import 'package:flashcards/features/decks/domain/usecases/deck_usecases.dart';
import 'package:flashcards/features/flashcards/domain/usecases/flashcard_usecases.dart';
import 'package:flashcards/features/statistics/domain/usecases/get_statistics_usecase.dart';
import 'package:flashcards/features/study/domain/entities/study_session.dart';
import 'package:flashcards/features/study/domain/usecases/study_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeDeckRepository decks;
  late FakeFlashcardRepository cards;
  late FakeStudySessionRepository sessions;
  const uuid = Uuid();

  setUp(() {
    decks = FakeDeckRepository();
    cards = FakeFlashcardRepository();
    sessions = FakeStudySessionRepository();
  });

  group('Колоды', () {
    test('создание: trim, uuid, даты', () async {
      final deck = await CreateDeckUseCase(decks, uuid, clock: () => t0)(
        title: '  Биология ',
        description: ' клетки ',
      );
      expect(deck.title, 'Биология');
      expect(deck.description, 'клетки');
      expect(deck.id, isNotEmpty);
      expect(deck.createdAt, t0);
      expect(decks.store[deck.id], deck);
    });

    test('создание: пустое и слишком длинное название — ValidationException', () async {
      final create = CreateDeckUseCase(decks, uuid);
      expect(() => create(title: '  '), throwsA(isA<ValidationException>()));
      expect(() => create(title: 'a' * 101), throwsA(isA<ValidationException>()));
      expect(
        () => create(title: 'ok', description: 'a' * 501),
        throwsA(isA<ValidationException>()),
      );
      expect(decks.store, isEmpty);
    });

    test('изменение: обновляет текст и updatedAt, createdAt не меняется', () async {
      decks.store['d1'] = makeDeck();
      final later = DateTime(2026, 2, 1);
      final updated = await UpdateDeckUseCase(decks, clock: () => later)(
        id: 'd1',
        title: 'New',
      );
      expect(updated.title, 'New');
      expect(updated.updatedAt, later);
      expect(updated.createdAt, t0);
    });

    test('изменение несуществующей колоды — NotFoundException', () {
      expect(
        () => UpdateDeckUseCase(decks)(id: 'nope', title: 'x'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('удаление каскадно убирает карточки и сессии, чужие не трогает', () async {
      decks.store['d1'] = makeDeck();
      decks.store['d2'] = makeDeck(id: 'd2');
      cards.store['c1'] = makeCard();
      cards.store['c2'] = makeCard(id: 'c2', deckId: 'd2');
      sessions.store['s1'] =
          StudySession(id: 's1', deckId: 'd1', startedAt: t0, totalCards: 1);
      sessions.store['s2'] =
          StudySession(id: 's2', deckId: 'd2', startedAt: t0, totalCards: 1);

      await DeleteDeckUseCase(decks, cards, sessions)('d1');

      expect(decks.store.keys, ['d2']);
      expect(cards.store.keys, ['c2']);
      expect(sessions.store.keys, ['s2']);
    });

    test('повторное удаление — NotFoundException', () async {
      expect(
        () => DeleteDeckUseCase(decks, cards, sessions)('nope'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('список: счётчики и прогресс колоды, пустая колода — 0%', () async {
      decks.store['d1'] = makeDeck();
      decks.store['d2'] = makeDeck(id: 'd2');
      cards.store['c1'] = makeCard(mastered: true);
      cards.store['c2'] = makeCard(id: 'c2');

      final result = await GetDecksUseCase(decks, cards)();
      final d1 = result.firstWhere((s) => s.deck.id == 'd1');
      final d2 = result.firstWhere((s) => s.deck.id == 'd2');
      expect(d1.totalCards, 2);
      expect(d1.masteredCards, 1);
      expect(d1.masteryPercentage, 50);
      expect(d2.totalCards, 0);
      expect(d2.masteryPercentage, 0);
    });
  });

  group('Карточки', () {
    test('создание: trim и проверка длины по 1000 после trim', () async {
      decks.store['d1'] = makeDeck();
      final create = CreateFlashcardUseCase(cards, decks, uuid, clock: () => t0);

      final card = await create(deckId: 'd1', front: ' Q ', back: '${'a' * 1000} ');
      expect(card.front, 'Q');
      expect(card.back.length, 1000);

      expect(
        () => create(deckId: 'd1', front: '', back: 'a'),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => create(deckId: 'd1', front: 'q', back: 'a' * 1001),
        throwsA(isA<ValidationException>()),
      );
    });

    test('создание в несуществующей колоде — NotFoundException', () {
      expect(
        () => CreateFlashcardUseCase(cards, decks, uuid)(deckId: 'x', front: 'q', back: 'a'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('изменение меняет текст, но сохраняет прогресс', () async {
      cards.store['c1'] =
          makeCard(knownCount: 2, unknownCount: 1, consecutive: 2, mastered: false);
      final updated =
          await UpdateFlashcardUseCase(cards)(id: 'c1', front: 'New Q', back: 'New A');
      expect(updated.front, 'New Q');
      expect(updated.knownCount, 2);
      expect(updated.consecutiveKnownCount, 2);
    });

    test('удаление не затрагивает другие карточки', () async {
      cards.store['c1'] = makeCard();
      cards.store['c2'] = makeCard(id: 'c2');
      await DeleteFlashcardUseCase(cards)('c1');
      expect(cards.store.keys, ['c2']);
    });
  });

  group('Обучение', () {
    test('старт: пустая колода — ValidationException', () {
      decks.store['d1'] = makeDeck();
      expect(
        () => StartStudySessionUseCase(decks, cards, uuid)('d1'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('старт: все карточки колоды по порядку создания', () async {
      decks.store['d1'] = makeDeck();
      cards.store['b'] = makeCard(id: 'b', at: DateTime(2026, 1, 2));
      cards.store['a'] = makeCard(id: 'a', at: DateTime(2026, 1, 1));
      cards.store['x'] = makeCard(id: 'x', deckId: 'other');

      final start = await StartStudySessionUseCase(decks, cards, uuid)('d1');
      expect(start.cards.map((c) => c.id), ['a', 'b']);
      expect(start.session.totalCards, 2);
      expect(start.session.isCompleted, false);
      expect(sessions.store, isEmpty); // до завершения ничего не пишется
    });

    test('ответ сохраняет прогресс карточки и обновляет счётчики сессии', () async {
      cards.store['c1'] = makeCard();
      final session = StudySession(id: 's', deckId: 'd1', startedAt: t0, totalCards: 1);

      final r = await SubmitCardAnswerUseCase(cards)(
        session: session,
        cardId: 'c1',
        known: true,
      );
      expect(r.session.knownAnswers, 1);
      expect(cards.store['c1']!.knownCount, 1);
      expect(cards.store['c1']!.consecutiveKnownCount, 1);
    });

    test('завершение: сохраняет сессию, считает освоенные карточки', () async {
      cards.store['c1'] = makeCard(mastered: true);
      cards.store['c2'] = makeCard(id: 'c2');
      final session = StudySession(id: 's', deckId: 'd1', startedAt: t0, totalCards: 2)
          .withAnswer(known: true)
          .withAnswer(known: false);

      final done = await CompleteStudySessionUseCase(sessions, cards, clock: () => t0)(session);
      expect(done.isCompleted, true);
      expect(done.masteredCards, 1);
      expect(done.knownPercentage, 50);
      expect(sessions.store['s'], done);
    });

    test('результаты: незавершённая или отсутствующая сессия — NotFoundException', () async {
      sessions.store['s'] = StudySession(id: 's', deckId: 'd1', startedAt: t0, totalCards: 1);
      final get = GetStudyResultsUseCase(sessions);
      expect(() => get('s'), throwsA(isA<NotFoundException>()));
      expect(() => get('missing'), throwsA(isA<NotFoundException>()));
    });
  });

  group('Статистика', () {
    test('пустое приложение — нули', () async {
      final s = await GetStatisticsUseCase(decks, cards, sessions)();
      expect(s.totalDecks, 0);
      expect(s.totalCards, 0);
      expect(s.cardsToReview, 0);
      expect(s.history, isEmpty);
    });

    test('агрегаты, пустая колода и история только завершённых сессий', () async {
      decks.store['d1'] = makeDeck(title: 'Beta');
      decks.store['d2'] = makeDeck(id: 'd2', title: 'Alpha'); // пустая
      cards.store['c1'] = makeCard(knownCount: 3, consecutive: 3, mastered: true);
      cards.store['c2'] = makeCard(id: 'c2', knownCount: 1, unknownCount: 2);

      final finished = StudySession(
        id: 's1',
        deckId: 'd1',
        startedAt: t0,
        completedAt: t0.add(const Duration(minutes: 5)),
        totalCards: 2,
        knownAnswers: 1,
        unknownAnswers: 1,
      );
      sessions.store['s1'] = finished;
      sessions.store['s2'] =
          StudySession(id: 's2', deckId: 'd1', startedAt: t0, totalCards: 2); // не завершена

      final s = await GetStatisticsUseCase(decks, cards, sessions)();
      expect(s.totalDecks, 2);
      expect(s.totalCards, 2);
      expect(s.masteredCards, 1);
      expect(s.cardsToReview, 1);
      expect(s.knownAnswers, 4);
      expect(s.unknownAnswers, 2);
      expect(s.completedSessions, 1);
      expect(s.viewedCards, 2);
      expect(s.decks.map((d) => d.title), ['Alpha', 'Beta']); // по алфавиту
      expect(s.decks.first.masteryPercentage, 0); // пустая колода
      expect(s.decks.last.masteryPercentage, 50);
      expect(s.history.single.session, finished);
      expect(s.history.single.deckTitle, 'Beta');
    });

    test('ошибка хранилища пробрасывается', () {
      decks.failWith = const StorageException();
      expect(
        () => GetStatisticsUseCase(decks, cards, sessions)(),
        throwsA(isA<StorageException>()),
      );
    });
  });

  test('errorMessage: известные и неизвестные ошибки', () {
    expect(errorMessage(const StorageException()), AppStrings.errStorage);
    expect(errorMessage(StateError('x')), AppStrings.errUnknown);
  });
}
