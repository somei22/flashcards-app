import 'package:bloc_test/bloc_test.dart';
import 'package:flashcards/core/errors/app_exception.dart';
import 'package:flashcards/core/strings/app_strings.dart';
import 'package:flashcards/features/decks/domain/usecases/deck_usecases.dart';
import 'package:flashcards/features/decks/presentation/cubit/decks_cubit.dart';
import 'package:flashcards/features/decks/presentation/cubit/decks_state.dart';
import 'package:flashcards/features/flashcards/domain/usecases/flashcard_usecases.dart';
import 'package:flashcards/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:flashcards/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:flashcards/features/settings/domain/entities/app_theme_mode.dart';
import 'package:flashcards/features/settings/domain/usecases/settings_usecases.dart';
import 'package:flashcards/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flashcards/features/statistics/domain/usecases/get_statistics_usecase.dart';
import 'package:flashcards/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:flashcards/features/study/domain/usecases/study_usecases.dart';
import 'package:flashcards/features/study/presentation/cubit/study_cubit.dart';
import 'package:flashcards/features/study/presentation/cubit/study_state.dart';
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

  DecksCubit decksCubit() => DecksCubit(
        getDecks: GetDecksUseCase(decks, cards),
        getDeck: GetDeckUseCase(decks),
        createDeck: CreateDeckUseCase(decks, uuid),
        updateDeck: UpdateDeckUseCase(decks),
        deleteDeck: DeleteDeckUseCase(decks, cards, sessions),
      );

  FlashcardsCubit flashcardsCubit() => FlashcardsCubit(
        getDeck: GetDeckUseCase(decks),
        getFlashcards: GetFlashcardsUseCase(cards),
        createFlashcard: CreateFlashcardUseCase(cards, decks, uuid),
        updateFlashcard: UpdateFlashcardUseCase(cards),
        deleteFlashcard: DeleteFlashcardUseCase(cards),
      );

  StudyCubit studyCubit() => StudyCubit(
        startSession: StartStudySessionUseCase(decks, cards, uuid),
        submitAnswer: SubmitCardAnswerUseCase(cards),
        completeSession: CompleteStudySessionUseCase(sessions, cards),
        getResults: GetStudyResultsUseCase(sessions),
      );

  group('DecksCubit', () {
    blocTest<DecksCubit, DecksState>(
      'load без колод: Loading → Empty',
      build: decksCubit,
      act: (c) => c.load(),
      expect: () => [const DecksLoading(), const DecksEmpty()],
    );

    blocTest<DecksCubit, DecksState>(
      'load с колодами: Loading → Loaded',
      setUp: () => decks.store['d1'] = makeDeck(),
      build: decksCubit,
      act: (c) => c.load(),
      expect: () => [const DecksLoading(), isA<DecksLoaded>()],
    );

    blocTest<DecksCubit, DecksState>(
      'ошибка репозитория: Loading → Error',
      setUp: () => decks.failWith = const StorageException(),
      build: decksCubit,
      act: (c) => c.load(),
      expect: () => [const DecksLoading(), const DecksError(AppStrings.errStorage)],
    );

    test('создание: список обновляется, ошибки нет', () async {
      final cubit = decksCubit();
      final error = await cubit.create(title: 'A', description: '');
      expect(error, isNull);
      expect(cubit.state, isA<DecksLoaded>());
      expect((cubit.state as DecksLoaded).decks.single.deck.title, 'A');
    });

    test('создание с пустым названием возвращает текст ошибки, состояние не меняется', () async {
      final cubit = decksCubit();
      final error = await cubit.create(title: ' ', description: '');
      expect(error, AppStrings.errTitleEmpty);
      expect(cubit.state, const DecksInitial());
    });

    test('изменение и удаление обновляют список', () async {
      decks.store['d1'] = makeDeck(title: 'Old');
      final cubit = decksCubit();

      expect(await cubit.update(id: 'd1', title: 'New', description: ''), isNull);
      expect((cubit.state as DecksLoaded).decks.single.deck.title, 'New');

      expect(await cubit.delete('d1'), isNull);
      expect(cubit.state, const DecksEmpty());
    });

    test('удаление уже отсутствующей колоды возвращает ошибку', () async {
      final cubit = decksCubit();
      expect(await cubit.delete('nope'), isNotNull);
    });
  });

  group('FlashcardsCubit', () {
    test('несуществующая колода: Error с notFound', () async {
      final cubit = flashcardsCubit();
      await cubit.load('missing');
      expect(cubit.state, isA<FlashcardsError>());
      expect((cubit.state as FlashcardsError).notFound, true);
    });

    test('пустая колода: Empty', () async {
      decks.store['d1'] = makeDeck();
      final cubit = flashcardsCubit();
      await cubit.load('d1');
      expect(cubit.state, FlashcardsEmpty(makeDeck()));
    });

    test('создание и удаление карточки меняют состояние', () async {
      decks.store['d1'] = makeDeck();
      final cubit = flashcardsCubit();
      await cubit.load('d1');

      expect(await cubit.create(deckId: 'd1', front: 'Q', back: 'A'), isNull);
      final loaded = cubit.state as FlashcardsLoaded;
      expect(loaded.cards.length, 1);

      expect(await cubit.delete(deckId: 'd1', cardId: loaded.cards.single.id), isNull);
      expect(cubit.state, isA<FlashcardsEmpty>());
    });

    test('валидация: пустая сторона не создаёт карточку', () async {
      decks.store['d1'] = makeDeck();
      final cubit = flashcardsCubit();
      await cubit.load('d1');
      expect(await cubit.create(deckId: 'd1', front: '', back: 'A'), AppStrings.errSideEmpty);
      expect(cards.store, isEmpty);
    });

    test('findCard находит карточку только в своей колоде', () async {
      decks.store['d1'] = makeDeck();
      cards.store['c1'] = makeCard();
      final cubit = flashcardsCubit();
      await cubit.load('d1');
      expect(cubit.findCard('d1', 'c1'), isNotNull);
      expect(cubit.findCard('other', 'c1'), isNull);
      expect(cubit.findCard('d1', 'zzz'), isNull);
    });
  });

  group('StudyCubit', () {
    setUp(() {
      decks.store['d1'] = makeDeck();
      cards.store['c1'] = makeCard(id: 'c1', at: DateTime(2026, 1, 1));
      cards.store['c2'] = makeCard(id: 'c2', at: DateTime(2026, 1, 2));
    });

    test('старт: InProgress, индекс 0', () async {
      final cubit = studyCubit();
      await cubit.start('d1');
      final s = cubit.state as StudyInProgress;
      expect(s.cards.length, 2);
      expect(s.currentIndex, 0);
      expect(s.currentCard.id, 'c1');
    });

    test('пустая колода: StudyError(isEmptyDeck)', () async {
      cards.store.clear();
      final cubit = studyCubit();
      await cubit.start('d1');
      expect((cubit.state as StudyError).isEmptyDeck, true);
    });

    test('полная сессия: ответы, прогресс карточек, сохранение результата', () async {
      final cubit = studyCubit();
      await cubit.start('d1');

      await cubit.answer(known: true);
      final mid = cubit.state as StudyInProgress;
      expect(mid.currentIndex, 1);
      expect(mid.knownAnswers, 1);

      await cubit.answer(known: false);
      final done = cubit.state as StudyCompleted;
      expect(done.session.knownAnswers, 1);
      expect(done.session.unknownAnswers, 1);
      expect(done.session.isCompleted, true);

      expect(cards.store['c1']!.knownCount, 1);
      expect(cards.store['c2']!.unknownCount, 1);
      expect(sessions.store[done.session.id], done.session);
    });

    test('досрочный выход: ответы карточек сохранены, сессия — нет', () async {
      final cubit = studyCubit();
      await cubit.start('d1');
      await cubit.answer(known: true);
      cubit.exit();

      expect(cubit.state, const StudyInitial());
      expect(sessions.store, isEmpty);
      expect(cards.store['c1']!.knownCount, 1);
    });

    test('ошибка записи: StudyError', () async {
      final cubit = studyCubit();
      await cubit.start('d1');
      cards.failWith = const StorageException();
      await cubit.answer(known: true);
      expect(cubit.state, isA<StudyError>());
    });

    test('loadResults: берёт сохранённую сессию', () async {
      final first = studyCubit();
      await first.start('d1');
      await first.answer(known: true);
      await first.answer(known: true);
      final id = (first.state as StudyCompleted).session.id;

      final second = studyCubit(); // «после перезапуска»
      await second.loadResults(id);
      expect((second.state as StudyCompleted).session.id, id);

      await second.loadResults('missing');
      expect((second.state as StudyError).notFound, true);
    });
  });

  group('StatisticsCubit', () {
    test('Loading → Loaded', () async {
      final cubit = StatisticsCubit(GetStatisticsUseCase(decks, cards, sessions));
      await cubit.load();
      expect(cubit.state, isA<StatisticsLoaded>());
    });

    test('ошибка: Error', () async {
      decks.failWith = const StorageException();
      final cubit = StatisticsCubit(GetStatisticsUseCase(decks, cards, sessions));
      await cubit.load();
      expect(cubit.state, const StatisticsError(AppStrings.errStorage));
    });
  });

  group('SettingsCubit', () {
    late FakeSettingsRepository settings;

    SettingsCubit build() => SettingsCubit(
          getThemeMode: GetThemeModeUseCase(settings),
          setThemeMode: SetThemeModeUseCase(settings),
        );

    setUp(() => settings = FakeSettingsRepository());

    test('load читает сохранённый режим', () async {
      settings.mode = AppThemeMode.dark;
      final cubit = build();
      await cubit.load();
      expect(cubit.state.themeMode, AppThemeMode.dark);
    });

    test('setThemeMode применяет и сохраняет', () async {
      final cubit = build();
      expect(await cubit.setThemeMode(AppThemeMode.light), isNull);
      expect(cubit.state.themeMode, AppThemeMode.light);
      expect(settings.mode, AppThemeMode.light);
    });

    test('ошибка сохранения откатывает режим', () async {
      final cubit = build();
      settings.failWith = const StorageException();
      expect(await cubit.setThemeMode(AppThemeMode.dark), AppStrings.errStorage);
      expect(cubit.state.themeMode, AppThemeMode.system);
    });

    test('ошибка чтения: остаётся системная тема', () async {
      settings.failWith = const StorageException();
      final cubit = build();
      await cubit.load();
      expect(cubit.state.themeMode, AppThemeMode.system);
    });
  });
}
