import 'package:equatable/equatable.dart';

import '../../../../core/utils/math_utils.dart';
import 'deck.dart';

/// Колода + агрегаты для списка: число карточек и прогресс освоения.
class DeckSummary extends Equatable {
  const DeckSummary({
    required this.deck,
    required this.totalCards,
    required this.masteredCards,
  });

  final Deck deck;
  final int totalCards;
  final int masteredCards;

  /// masteryPercentage = masteredCards / totalCards * 100 (0, если карточек нет).
  double get masteryPercentage => percentage(masteredCards, totalCards);

  @override
  List<Object?> get props => [deck, totalCards, masteredCards];
}
