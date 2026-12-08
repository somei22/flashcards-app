import 'package:uuid/uuid.dart';

import '../../../../core/utils/validators.dart';
import '../../../flashcards/domain/repositories/flashcard_repository.dart';
import '../../../study/domain/repositories/study_session_repository.dart';
import '../entities/deck.dart';
import '../entities/deck_summary.dart';
import '../repositories/deck_repository.dart';

class GetDecksUseCase {
  const GetDecksUseCase(this._decks, this._cards);

  final DeckRepository _decks;
  final FlashcardRepository _cards;

  Future<List<DeckSummary>> call() async {
    final decks = await _decks.getDecks();
    final cards = await _cards.getAll();

    final total = <String, int>{};
    final mastered = <String, int>{};
    for (final card in cards) {
      total[card.deckId] = (total[card.deckId] ?? 0) + 1;
      if (card.isMastered) {
        mastered[card.deckId] = (mastered[card.deckId] ?? 0) + 1;
      }
    }

    final summaries = [
      for (final deck in decks)
        DeckSummary(
          deck: deck,
          totalCards: total[deck.id] ?? 0,
          masteredCards: mastered[deck.id] ?? 0,
        ),
    ]..sort((a, b) => b.deck.updatedAt.compareTo(a.deck.updatedAt));
    return summaries;
  }
}

class GetDeckUseCase {
  const GetDeckUseCase(this._decks);

  final DeckRepository _decks;

  Future<Deck> call(String id) => _decks.getDeck(id);
}

class CreateDeckUseCase {
  CreateDeckUseCase(this._decks, this._uuid, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DeckRepository _decks;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Future<Deck> call({required String title, String description = ''}) async {
    Validators.check(Validators.deckTitle(title));
    Validators.check(Validators.deckDescription(description));

    final now = _clock();
    final deck = Deck(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _decks.createDeck(deck);
    return deck;
  }
}

class UpdateDeckUseCase {
  UpdateDeckUseCase(this._decks, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DeckRepository _decks;
  final DateTime Function() _clock;

  Future<Deck> call({
    required String id,
    required String title,
    String description = '',
  }) async {
    Validators.check(Validators.deckTitle(title));
    Validators.check(Validators.deckDescription(description));

    final existing = await _decks.getDeck(id);
    final updated = existing.copyWith(
      title: title.trim(),
      description: description.trim(),
      updatedAt: _clock(),
    );
    await _decks.updateDeck(updated);
    return updated;
  }
}

/// Удаляет колоду вместе со всеми карточками, их прогрессом и учебными сессиями.
class DeleteDeckUseCase {
  const DeleteDeckUseCase(this._decks, this._cards, this._sessions);

  final DeckRepository _decks;
  final FlashcardRepository _cards;
  final StudySessionRepository _sessions;

  Future<void> call(String id) async {
    await _decks.getDeck(id); // NotFoundException, если уже удалена
    await _cards.deleteByDeck(id);
    await _sessions.deleteByDeck(id);
    await _decks.deleteDeck(id);
  }
}
