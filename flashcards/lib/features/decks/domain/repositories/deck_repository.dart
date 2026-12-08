import '../entities/deck.dart';

abstract interface class DeckRepository {
  Future<List<Deck>> getDecks();

  /// Бросает NotFoundException, если колоды нет.
  Future<Deck> getDeck(String id);

  Future<void> createDeck(Deck deck);

  /// Бросает NotFoundException, если колоды нет.
  Future<void> updateDeck(Deck deck);

  /// Бросает NotFoundException, если колоды нет.
  Future<void> deleteDeck(String id);
}
