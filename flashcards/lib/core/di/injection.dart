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

final sl = GetIt.instance;

abstract final class HiveBoxes {
  static const decks = 'decks';
  static const flashcards = 'flashcards';
}

/// Вызывать после Hive.initFlutter().
Future<void> configureDependencies() async {
  final decksBox = await Hive.openBox<Map>(HiveBoxes.decks);
  final cardsBox = await Hive.openBox<Map>(HiveBoxes.flashcards);

  sl
    ..registerLazySingleton<Uuid>(() => const Uuid())
    // Data sources
    ..registerLazySingleton(() => DeckLocalDataSource(decksBox))
    ..registerLazySingleton(() => FlashcardLocalDataSource(cardsBox))
    // Repositories
    ..registerLazySingleton<DeckRepository>(() => DeckRepositoryImpl(sl()))
    ..registerLazySingleton<FlashcardRepository>(() => FlashcardRepositoryImpl(sl()))
    // Use cases: decks
    ..registerLazySingleton(() => GetDecksUseCase(sl(), sl()))
    ..registerLazySingleton(() => GetDeckUseCase(sl()))
    ..registerLazySingleton(() => CreateDeckUseCase(sl(), sl()))
    ..registerLazySingleton(() => UpdateDeckUseCase(sl()))
    ..registerLazySingleton(() => DeleteDeckUseCase(sl(), sl()))
    // Use cases: flashcards
    ..registerLazySingleton(() => GetFlashcardsUseCase(sl()))
    ..registerLazySingleton(() => CreateFlashcardUseCase(sl(), sl(), sl()))
    ..registerLazySingleton(() => UpdateFlashcardUseCase(sl()))
    ..registerLazySingleton(() => DeleteFlashcardUseCase(sl()))
    // Cubits (общие для приложения, провайдятся в корне)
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
