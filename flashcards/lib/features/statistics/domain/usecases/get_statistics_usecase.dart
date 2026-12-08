import '../../../decks/domain/repositories/deck_repository.dart';
import '../../../flashcards/domain/repositories/flashcard_repository.dart';
import '../../../study/domain/repositories/study_session_repository.dart';
import '../entities/statistics.dart';

/// Собирает статистику из репозиториев колод, карточек и сессий.
class GetStatisticsUseCase {
  const GetStatisticsUseCase(this._decks, this._cards, this._sessions);

  final DeckRepository _decks;
  final FlashcardRepository _cards;
  final StudySessionRepository _sessions;

  Future<AppStatistics> call() async {
    final decks = await _decks.getDecks();
    final cards = await _cards.getAll();
    final sessions = await _sessions.getAll();

    final total = <String, int>{};
    final mastered = <String, int>{};
    var known = 0;
    var unknown = 0;
    for (final card in cards) {
      total[card.deckId] = (total[card.deckId] ?? 0) + 1;
      if (card.isMastered) mastered[card.deckId] = (mastered[card.deckId] ?? 0) + 1;
      known += card.knownCount;
      unknown += card.unknownCount;
    }

    final deckStats = [
      for (final deck in decks)
        DeckStatistics(
          deckId: deck.id,
          title: deck.title,
          totalCards: total[deck.id] ?? 0,
          masteredCards: mastered[deck.id] ?? 0,
        ),
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

    final titles = {for (final d in decks) d.id: d.title};
    final history = [
      for (final s in sessions)
        if (s.isCompleted && titles.containsKey(s.deckId))
          SessionHistoryItem(session: s, deckTitle: titles[s.deckId]!),
    ]..sort((a, b) => b.session.completedAt!.compareTo(a.session.completedAt!));

    final totalCards = deckStats.fold<int>(0, (sum, d) => sum + d.totalCards);
    final masteredCards = deckStats.fold<int>(0, (sum, d) => sum + d.masteredCards);

    return AppStatistics(
      totalDecks: decks.length,
      totalCards: totalCards,
      masteredCards: masteredCards,
      knownAnswers: known,
      unknownAnswers: unknown,
      completedSessions: history.length,
      viewedCards: history.fold<int>(0, (sum, h) => sum + h.session.totalAnswers),
      decks: deckStats,
      history: history,
    );
  }
}
