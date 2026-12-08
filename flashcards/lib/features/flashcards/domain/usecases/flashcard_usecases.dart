import 'package:uuid/uuid.dart';

import '../../../../core/utils/validators.dart';
import '../../../decks/domain/repositories/deck_repository.dart';
import '../entities/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class GetFlashcardsUseCase {
  const GetFlashcardsUseCase(this._cards);

  final FlashcardRepository _cards;

  /// Карточки колоды, старые сверху.
  Future<List<Flashcard>> call(String deckId) async {
    final cards = await _cards.getByDeck(deckId);
    return [...cards]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
}

class CreateFlashcardUseCase {
  CreateFlashcardUseCase(this._cards, this._decks, this._uuid, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final FlashcardRepository _cards;
  final DeckRepository _decks;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Future<Flashcard> call({
    required String deckId,
    required String front,
    required String back,
  }) async {
    Validators.check(Validators.cardSide(front));
    Validators.check(Validators.cardSide(back));
    await _decks.getDeck(deckId); // NotFoundException, если колоды нет

    final now = _clock();
    final card = Flashcard(
      id: _uuid.v4(),
      deckId: deckId,
      front: front.trim(),
      back: back.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _cards.create(card);
    return card;
  }
}

class UpdateFlashcardUseCase {
  UpdateFlashcardUseCase(this._cards, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final FlashcardRepository _cards;
  final DateTime Function() _clock;

  /// Меняет только текст; прогресс освоения сохраняется.
  Future<Flashcard> call({
    required String id,
    required String front,
    required String back,
  }) async {
    Validators.check(Validators.cardSide(front));
    Validators.check(Validators.cardSide(back));

    final existing = await _cards.getById(id);
    final updated = existing.copyWith(
      front: front.trim(),
      back: back.trim(),
      updatedAt: _clock(),
    );
    await _cards.update(updated);
    return updated;
  }
}

class DeleteFlashcardUseCase {
  const DeleteFlashcardUseCase(this._cards);

  final FlashcardRepository _cards;

  Future<void> call(String id) => _cards.delete(id);
}
