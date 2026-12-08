import '../entities/flashcard.dart';

abstract interface class FlashcardRepository {
  Future<List<Flashcard>> getAll();

  Future<List<Flashcard>> getByDeck(String deckId);

  /// Бросает NotFoundException, если карточки нет.
  Future<Flashcard> getById(String id);

  Future<void> create(Flashcard card);

  /// Бросает NotFoundException, если карточки нет.
  Future<void> update(Flashcard card);

  /// Бросает NotFoundException, если карточки нет.
  Future<void> delete(String id);

  Future<void> deleteByDeck(String deckId);
}
