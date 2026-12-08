import 'package:equatable/equatable.dart';

import '../../../../core/utils/math_utils.dart';
import '../../../study/domain/entities/study_session.dart';

/// Прогресс одной колоды.
class DeckStatistics extends Equatable {
  const DeckStatistics({
    required this.deckId,
    required this.title,
    required this.totalCards,
    required this.masteredCards,
  });

  final String deckId;
  final String title;
  final int totalCards;
  final int masteredCards;

  /// masteryPercentage = masteredCards / totalCards * 100 (0 для пустой колоды).
  double get masteryPercentage => percentage(masteredCards, totalCards);

  @override
  List<Object?> get props => [deckId, title, totalCards, masteredCards];
}

/// Завершённая сессия с названием колоды (для истории).
class SessionHistoryItem extends Equatable {
  const SessionHistoryItem({required this.session, required this.deckTitle});

  final StudySession session;
  final String deckTitle;

  @override
  List<Object?> get props => [session, deckTitle];
}

class AppStatistics extends Equatable {
  const AppStatistics({
    required this.totalDecks,
    required this.totalCards,
    required this.masteredCards,
    required this.knownAnswers,
    required this.unknownAnswers,
    required this.completedSessions,
    required this.viewedCards,
    required this.decks,
    required this.history,
  });

  final int totalDecks;
  final int totalCards;
  final int masteredCards;

  /// Все ответы по всем карточкам (включая прерванные сессии).
  final int knownAnswers;
  final int unknownAnswers;

  final int completedSessions;

  /// Карточек, просмотренных в завершённых сессиях.
  final int viewedCards;

  final List<DeckStatistics> decks;

  /// Завершённые сессии, новые сверху.
  final List<SessionHistoryItem> history;

  /// Карточки, которые ещё не освоены.
  int get cardsToReview => totalCards - masteredCards;

  @override
  List<Object?> get props => [
        totalDecks,
        totalCards,
        masteredCards,
        knownAnswers,
        unknownAnswers,
        completedSessions,
        viewedCards,
        decks,
        history,
      ];
}
