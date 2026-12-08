import 'dart:io';

import 'package:flashcards/core/errors/app_exception.dart';
import 'package:flashcards/features/decks/data/datasources/deck_local_data_source.dart';
import 'package:flashcards/features/decks/data/models/deck_model.dart';
import 'package:flashcards/features/decks/data/repositories/deck_repository_impl.dart';
import 'package:flashcards/features/flashcards/data/datasources/flashcard_local_data_source.dart';
import 'package:flashcards/features/flashcards/data/models/flashcard_model.dart';
import 'package:flashcards/features/flashcards/data/repositories/flashcard_repository_impl.dart';
import 'package:flashcards/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:flashcards/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:flashcards/features/settings/domain/entities/app_theme_mode.dart';
import 'package:flashcards/features/study/data/datasources/study_session_local_data_source.dart';
import 'package:flashcards/features/study/data/models/study_session_model.dart';
import 'package:flashcards/features/study/data/repositories/study_session_repository_impl.dart';
import 'package:flashcards/features/study/domain/entities/study_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/fakes.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('flashcards_hive_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  group('Модели', () {
    test('Deck: entity → map → entity', () {
      final deck = makeDeck(title: 'T');
      expect(DeckModel.fromMap(DeckModel.fromEntity(deck).toMap()).toEntity(), deck);
    });

    test('Flashcard: сохраняются прогресс и даты', () {
      final card = makeCard(knownCount: 4, unknownCount: 2, consecutive: 3, mastered: true);
      final restored = FlashcardModel.fromMap(FlashcardModel.fromEntity(card).toMap());
      expect(restored.toEntity(), card);
    });

    test('Session: незавершённая и завершённая', () {
      final open = StudySession(id: 's', deckId: 'd', startedAt: t0, totalCards: 3);
      expect(StudySessionModel.fromMap(StudySessionModel.fromEntity(open).toMap()).toEntity(), open);

      final done = open.withAnswer(known: true).complete(at: t0, masteredCards: 1);
      expect(StudySessionModel.fromMap(StudySessionModel.fromEntity(done).toMap()).toEntity(), done);
    });
  });

  group('Репозиторий колод', () {
    late Box<Map> box;
    late DeckRepositoryImpl repo;

    setUp(() async {
      box = await Hive.openBox<Map>('decks');
      repo = DeckRepositoryImpl(DeckLocalDataSource(box));
    });

    test('создание, чтение, изменение, удаление', () async {
      await repo.createDeck(makeDeck());
      expect((await repo.getDecks()).length, 1);
      expect(await repo.getDeck('d1'), makeDeck());

      await repo.updateDeck(makeDeck(title: 'New'));
      expect((await repo.getDeck('d1')).title, 'New');

      await repo.deleteDeck('d1');
      expect(await repo.getDecks(), isEmpty);
    });

    test('отсутствующая колода — NotFoundException', () async {
      expect(() => repo.getDeck('x'), throwsA(isA<NotFoundException>()));
      expect(() => repo.updateDeck(makeDeck(id: 'x')), throwsA(isA<NotFoundException>()));
      expect(() => repo.deleteDeck('x'), throwsA(isA<NotFoundException>()));
    });

    test('повреждённая запись — StorageException, без падения', () async {
      await box.put('bad', {'id': 123});
      expect(() => repo.getDecks(), throwsA(isA<StorageException>()));
    });
  });

  group('Репозиторий карточек', () {
    late Box<Map> box;
    late FlashcardRepositoryImpl repo;

    setUp(() async {
      box = await Hive.openBox<Map>('flashcards');
      repo = FlashcardRepositoryImpl(FlashcardLocalDataSource(box));
    });

    test('обновление сохраняет прогресс', () async {
      await repo.create(makeCard());
      await repo.update(makeCard(knownCount: 2, consecutive: 2));
      final card = await repo.getById('c1');
      expect(card.knownCount, 2);
      expect(card.consecutiveKnownCount, 2);
    });

    test('getByDeck и deleteByDeck затрагивают только свою колоду', () async {
      await repo.create(makeCard(id: 'a', deckId: 'd1'));
      await repo.create(makeCard(id: 'b', deckId: 'd1'));
      await repo.create(makeCard(id: 'c', deckId: 'd2'));

      expect((await repo.getByDeck('d1')).length, 2);
      await repo.deleteByDeck('d1');
      expect(await repo.getByDeck('d1'), isEmpty);
      expect((await repo.getAll()).single.id, 'c');
    });

    test('удаление отсутствующей карточки — NotFoundException', () {
      expect(() => repo.delete('x'), throwsA(isA<NotFoundException>()));
    });

    test('данные переживают закрытие и повторное открытие хранилища', () async {
      await repo.create(makeCard(knownCount: 1));
      await box.close();

      final reopened = await Hive.openBox<Map>('flashcards');
      final again = FlashcardRepositoryImpl(FlashcardLocalDataSource(reopened));
      expect((await again.getById('c1')).knownCount, 1);
    });
  });

  group('Репозиторий сессий', () {
    test('сохранение, чтение и каскадное удаление по колоде', () async {
      final box = await Hive.openBox<Map>('sessions');
      final repo = StudySessionRepositoryImpl(StudySessionLocalDataSource(box));
      final s1 = StudySession(id: 's1', deckId: 'd1', startedAt: t0, totalCards: 1)
          .complete(at: t0, masteredCards: 0);
      final s2 = StudySession(id: 's2', deckId: 'd2', startedAt: t0, totalCards: 1);

      await repo.save(s1);
      await repo.save(s2);
      expect(await repo.getById('s1'), s1);

      await repo.deleteByDeck('d1');
      expect((await repo.getAll()).single.id, 's2');
      expect(() => repo.getById('s1'), throwsA(isA<NotFoundException>()));
    });
  });

  group('Настройки', () {
    test('по умолчанию system, значение сохраняется между открытиями', () async {
      var box = await Hive.openBox<String>('settings');
      var repo = SettingsRepositoryImpl(SettingsLocalDataSource(box));
      expect(await repo.getThemeMode(), AppThemeMode.system);

      await repo.setThemeMode(AppThemeMode.dark);
      await box.close();

      box = await Hive.openBox<String>('settings');
      repo = SettingsRepositoryImpl(SettingsLocalDataSource(box));
      expect(await repo.getThemeMode(), AppThemeMode.dark);
    });

    test('повреждённое значение даёт system', () async {
      final box = await Hive.openBox<String>('settings');
      await box.put('themeMode', 'neon');
      final repo = SettingsRepositoryImpl(SettingsLocalDataSource(box));
      expect(await repo.getThemeMode(), AppThemeMode.system);
    });
  });
}
