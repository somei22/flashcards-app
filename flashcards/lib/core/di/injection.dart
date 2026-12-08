import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../features/decks/data/datasources/deck_local_data_source.dart';
import '../../features/decks/data/repositories/deck_repository_impl.dart';
import '../../features/decks/domain/repositories/deck_repository.dart';
import '../../features/decks/domain/usecases/deck_usecases.dart';
import '../../features/decks/presentation/cubit/decks_cubit.dart';
import '../../features/flashcards/data/datasources/flashcard_local_data_source.dart';
import '../../features/flashcards/data/repositories/flashcard_repository_impl.dart';
import '../../features/flashcards/domain/repositories/flashcard_repository.dart';
import '../../features/flashcards/domain/usecases/flashcard_usecases.dart';
import '../../features/flashcards/presentation/cubit/flashcards_cubit.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/statistics/domain/usecases/get_statistics_usecase.dart';
import '../../features/statistics/presentation/cubit/statistics_cubit.dart';
import '../../features/study/data/datasources/study_session_local_data_source.dart';
import '../../features/study/data/repositories/study_session_repository_impl.dart';
import '../../features/study/domain/repositories/study_session_repository.dart';
import '../../features/study/domain/usecases/study_usecases.dart';
import '../../features/study/presentation/cubit/study_cubit.dart';

final sl = GetIt.instance;

abstract final class HiveBoxes {
  static const decks = 'decks';
  static const flashcards = 'flashcards';
  static const sessions = 'study_sessions';
  static const settings = 'settings';
}

/// Вызывать после Hive.initFlutter().
Future<void> configureDependencies() async {
  final decksBox = await Hive.openBox<Map>(HiveBoxes.decks);
  final cardsBox = await Hive.openBox<Map>(HiveBoxes.flashcards);
  final sessionsBox = await Hive.openBox<Map>(HiveBoxes.sessions);
  final settingsBox = await Hive.openBox<String>(HiveBoxes.settings);

  sl
    ..registerLazySingleton<Uuid>(() => const Uuid())
    // Data sources
    ..registerLazySingleton(() => DeckLocalDataSource(decksBox))
    ..registerLazySingleton(() => FlashcardLocalDataSource(cardsBox))
    ..registerLazySingleton(() => StudySessionLocalDataSource(sessionsBox))
    ..registerLazySingleton(() => SettingsLocalDataSource(settingsBox))
    // Repositories
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(sl()))
    ..registerLazySingleton<StudySessionRepository>(
      () => StudySessionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<DeckRepository>(() => DeckRepositoryImpl(sl()))
    ..registerLazySingleton<FlashcardRepository>(() => FlashcardRepositoryImpl(sl()))
    // Use cases: decks
    ..registerLazySingleton(() => GetDecksUseCase(sl(), sl()))
    ..registerLazySingleton(() => GetDeckUseCase(sl()))
    ..registerLazySingleton(() => CreateDeckUseCase(sl(), sl()))
    ..registerLazySingleton(() => UpdateDeckUseCase(sl()))
    ..registerLazySingleton(() => DeleteDeckUseCase(sl(), sl(), sl()))
    // Use cases: flashcards
    ..registerLazySingleton(() => GetFlashcardsUseCase(sl()))
    ..registerLazySingleton(() => CreateFlashcardUseCase(sl(), sl(), sl()))
    ..registerLazySingleton(() => UpdateFlashcardUseCase(sl()))
    ..registerLazySingleton(() => DeleteFlashcardUseCase(sl()))
    // Use cases: study
    ..registerLazySingleton(() => StartStudySessionUseCase(sl(), sl(), sl()))
    ..registerLazySingleton(() => SubmitCardAnswerUseCase(sl()))
    ..registerLazySingleton(() => CompleteStudySessionUseCase(sl(), sl()))
    ..registerLazySingleton(() => GetStudyResultsUseCase(sl()))
    // Use cases: statistics, settings
    ..registerLazySingleton(() => GetStatisticsUseCase(sl(), sl(), sl()))
    ..registerLazySingleton(() => GetThemeModeUseCase(sl()))
    ..registerLazySingleton(() => SetThemeModeUseCase(sl()))
    // Cubits (общие для приложения, провайдятся в корне)
    ..registerLazySingleton(() => StatisticsCubit(sl()))
    ..registerLazySingleton(
      () => SettingsCubit(getThemeMode: sl(), setThemeMode: sl()),
    )
    ..registerLazySingleton(
      () => StudyCubit(
        startSession: sl(),
        submitAnswer: sl(),
        completeSession: sl(),
        getResults: sl(),
      ),
    )
    ..registerLazySingleton(
      () => DecksCubit(
        getDecks: sl(),
        getDeck: sl(),
        createDeck: sl(),
        updateDeck: sl(),
        deleteDeck: sl(),
      ),
    )
    ..registerLazySingleton(
      () => FlashcardsCubit(
        getDeck: sl(),
        getFlashcards: sl(),
        createFlashcard: sl(),
        updateFlashcard: sl(),
        deleteFlashcard: sl(),
      ),
    );
}
