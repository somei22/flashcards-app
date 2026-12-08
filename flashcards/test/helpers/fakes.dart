import 'package:flashcards/core/errors/app_exception.dart';
import 'package:flashcards/features/decks/domain/entities/deck.dart';
import 'package:flashcards/features/decks/domain/repositories/deck_repository.dart';
import 'package:flashcards/features/flashcards/domain/entities/flashcard.dart';
import 'package:flashcards/features/flashcards/domain/repositories/flashcard_repository.dart';
import 'package:flashcards/features/settings/domain/entities/app_theme_mode.dart';
import 'package:flashcards/features/settings/domain/repositories/settings_repository.dart';
import 'package:flashcards/features/study/domain/entities/study_session.dart';
import 'package:flashcards/features/study/domain/repositories/study_session_repository.dart';

final t0 = DateTime(2026, 1, 1, 10);

Deck makeDeck({String id = 'd1', String title = 'Deck', DateTime? at}) => Deck(
      id: id,
      title: title,
      description: '',
      createdAt: at ?? t0,
      updatedAt: at ?? t0,
    );

Flashcard makeCard({
  String id = 'c1',
  String deckId = 'd1',
  String front = 'Q',
  String back = 'A',
  int knownCount = 0,
  int unknownCount = 0,
  int consecutive = 0,
  bool mastered = false,
  DateTime? at,
}) =>
    Flashcard(
      id: id,
      deckId: deckId,
      front: front,
      back: back,
      knownCount: knownCount,
      unknownCount: unknownCount,
      consecutiveKnownCount: consecutive,
      isMastered: mastered,
      createdAt: at ?? t0,
      updatedAt: at ?? t0,
    );

/// Если задано [failWith], любая операция бросает это исключение.
class FakeDeckRepository implements DeckRepository {
  final Map<String, Deck> store = {};
  AppException? failWith;

  void _check() {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<List<Deck>> getDecks() async {
    _check();
    return store.values.toList();
  }

  @override
  Future<Deck> getDeck(String id) async {
    _check();
    return store[id] ?? (throw const NotFoundException('deck not found'));
  }

  @override
  Future<void> createDeck(Deck deck) async {
    _check();
    store[deck.id] = deck;
  }

  @override
  Future<void> updateDeck(Deck deck) async {
    _check();
    if (!store.containsKey(deck.id)) throw const NotFoundException('deck not found');
    store[deck.id] = deck;
  }

  @override
  Future<void> deleteDeck(String id) async {
    _check();
    if (store.remove(id) == null) throw const NotFoundException('deck not found');
  }
}

class FakeFlashcardRepository implements FlashcardRepository {
  final Map<String, Flashcard> store = {};
  AppException? failWith;

  void _check() {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<List<Flashcard>> getAll() async {
    _check();
    return store.values.toList();
  }

  @override
  Future<List<Flashcard>> getByDeck(String deckId) async {
    _check();
    return store.values.where((c) => c.deckId == deckId).toList();
  }

  @override
  Future<Flashcard> getById(String id) async {
    _check();
    return store[id] ?? (throw const NotFoundException('card not found'));
  }

  @override
  Future<void> create(Flashcard card) async {
    _check();
    store[card.id] = card;
  }

  @override
  Future<void> update(Flashcard card) async {
    _check();
    if (!store.containsKey(card.id)) throw const NotFoundException('card not found');
    store[card.id] = card;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    if (store.remove(id) == null) throw const NotFoundException('card not found');
  }

  @override
  Future<void> deleteByDeck(String deckId) async {
    _check();
    store.removeWhere((_, c) => c.deckId == deckId);
  }
}

class FakeStudySessionRepository implements StudySessionRepository {
  final Map<String, StudySession> store = {};
  AppException? failWith;

  void _check() {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> save(StudySession session) async {
    _check();
    store[session.id] = session;
  }

  @override
  Future<StudySession> getById(String id) async {
    _check();
    return store[id] ?? (throw const NotFoundException('session not found'));
  }

  @override
  Future<List<StudySession>> getAll() async {
    _check();
    return store.values.toList();
  }

  @override
  Future<void> deleteByDeck(String deckId) async {
    _check();
    store.removeWhere((_, s) => s.deckId == deckId);
  }
}

class FakeSettingsRepository implements SettingsRepository {
  AppThemeMode mode = AppThemeMode.system;
  AppException? failWith;

  @override
  Future<AppThemeMode> getThemeMode() async {
    if (failWith != null) throw failWith!;
    return mode;
  }

  @override
  Future<void> setThemeMode(AppThemeMode value) async {
    if (failWith != null) throw failWith!;
    mode = value;
  }
}
