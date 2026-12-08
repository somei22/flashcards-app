import 'package:flashcards/core/router/app_router.dart';
import 'package:flashcards/core/strings/app_strings.dart';
import 'package:flashcards/features/decks/domain/usecases/deck_usecases.dart';
import 'package:flashcards/features/decks/presentation/cubit/decks_cubit.dart';
import 'package:flashcards/features/flashcards/domain/usecases/flashcard_usecases.dart';
import 'package:flashcards/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:flashcards/features/flashcards/domain/entities/flashcard.dart';
import 'package:flashcards/features/settings/domain/usecases/settings_usecases.dart';
import 'package:flashcards/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flashcards/features/statistics/domain/usecases/get_statistics_usecase.dart';
import 'package:flashcards/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:flashcards/features/study/domain/usecases/study_usecases.dart';
import 'package:flashcards/features/study/presentation/cubit/study_cubit.dart';
import 'package:flashcards/features/study/presentation/widgets/study_card_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeDeckRepository decks;
  late FakeFlashcardRepository cards;
  late FakeStudySessionRepository sessions;
  late FakeSettingsRepository settings;
  const uuid = Uuid();

  setUp(() {
    decks = FakeDeckRepository();
    cards = FakeFlashcardRepository();
    sessions = FakeStudySessionRepository();
    settings = FakeSettingsRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final decksCubit = DecksCubit(
      getDecks: GetDecksUseCase(decks, cards),
      getDeck: GetDeckUseCase(decks),
      createDeck: CreateDeckUseCase(decks, uuid),
      updateDeck: UpdateDeckUseCase(decks),
      deleteDeck: DeleteDeckUseCase(decks, cards, sessions),
    )..load();
    final flashcardsCubit = FlashcardsCubit(
      getDeck: GetDeckUseCase(decks),
      getFlashcards: GetFlashcardsUseCase(cards),
      createFlashcard: CreateFlashcardUseCase(cards, decks, uuid),
      updateFlashcard: UpdateFlashcardUseCase(cards),
      deleteFlashcard: DeleteFlashcardUseCase(cards),
    );
    final studyCubit = StudyCubit(
      startSession: StartStudySessionUseCase(decks, cards, uuid),
      submitAnswer: SubmitCardAnswerUseCase(cards),
      completeSession: CompleteStudySessionUseCase(sessions, cards),
      getResults: GetStudyResultsUseCase(sessions),
    );
    final statisticsCubit = StatisticsCubit(GetStatisticsUseCase(decks, cards, sessions));
    final settingsCubit = SettingsCubit(
      getThemeMode: GetThemeModeUseCase(settings),
      setThemeMode: SetThemeModeUseCase(settings),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: decksCubit),
          BlocProvider.value(value: flashcardsCubit),
          BlocProvider.value(value: studyCubit),
          BlocProvider.value(value: statisticsCubit),
          BlocProvider.value(value: settingsCubit),
        ],
        child: MaterialApp.router(routerConfig: buildRouter()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('пустое состояние главного экрана предлагает создать колоду', (tester) async {
    await pumpApp(tester);
    expect(find.text(AppStrings.emptyDecksTitle), findsOneWidget);
    expect(find.text(AppStrings.createFirstDeck), findsOneWidget);
  });

  testWidgets('создание колоды: валидация у поля и появление в списке', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text(AppStrings.createFirstDeck));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.errTitleEmpty), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Biology');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsOneWidget);
    expect(decks.store.length, 1);
  });

  testWidgets('выход из формы с изменениями требует подтверждения', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(AppStrings.createFirstDeck));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Draft');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.unsavedTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.stay));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsWidgets); // остались на форме

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.leave));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.emptyDecksTitle), findsOneWidget);
    expect(decks.store, isEmpty);
  });

  testWidgets('пустая колода: обучение недоступно, предлагается добавить карточки',
      (tester) async {
    decks.store['d1'] = makeDeck(title: 'Empty');
    await pumpApp(tester);

    await tester.tap(find.text('Empty'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.noCardsTitle), findsOneWidget);
    expect(find.text(AppStrings.addCard), findsOneWidget);
    final start = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(AppStrings.startStudy),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(start.onPressed, isNull);
  });

  testWidgets('экран обучения: ответ доступен только после переворота', (tester) async {
    decks.store['d1'] = makeDeck(title: 'Deck');
    cards.store['c1'] = makeCard(id: 'c1', front: 'Question', back: 'Answer');
    await pumpApp(tester);

    await tester.tap(find.text('Deck'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.startStudy));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.positionOf(1, 1)), findsOneWidget);

    await tester.tap(find.text(AppStrings.know)); // ещё не перевернули
    await tester.pumpAndSettle();
    expect(sessions.store, isEmpty);
    expect(cards.store['c1']!.knownCount, 0);

    await tester.tap(find.text('Question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.know));
    await tester.pumpAndSettle();

    // последняя карточка → экран результатов
    expect(find.text(AppStrings.resultsTitle), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(cards.store['c1']!.knownCount, 1);
    expect(sessions.store.length, 1);
  });

  testWidgets('настройки: выбор тёмной темы сохраняется', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.themeDark));
    await tester.pumpAndSettle();
    expect(settings.mode.name, 'dark');
  });

  testWidgets('StudyCardView: кнопки включаются после переворота', (tester) async {
    bool? answer;
    final Flashcard card = makeCard(front: 'Front', back: 'Back');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StudyCardView(card: card, onAnswer: (v) => answer = v)),
      ),
    );

    await tester.tap(find.text(AppStrings.dontKnow));
    await tester.pump();
    expect(answer, isNull);

    await tester.tap(find.text('Front'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.dontKnow));
    await tester.pump();
    expect(answer, false);
  });
}
