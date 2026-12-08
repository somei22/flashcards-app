import 'package:equatable/equatable.dart';

import '../../../../core/utils/math_utils.dart';

class StudySession extends Equatable {
  const StudySession({
    required this.id,
    required this.deckId,
    required this.startedAt,
    this.completedAt,
    required this.totalCards,
    this.knownAnswers = 0,
    this.unknownAnswers = 0,
    this.masteredCards = 0,
  });

  final String id;
  final String deckId;
  final DateTime startedAt;

  /// null, пока сессия не завершена.
  final DateTime? completedAt;

  /// Сколько карточек в сессии.
  final int totalCards;
  final int knownAnswers;
  final int unknownAnswers;

  /// Сколько карточек колоды было освоено на момент завершения сессии.
  final int masteredCards;

  bool get isCompleted => completedAt != null;

  /// Сколько карточек уже просмотрено (получили ответ).
  int get totalAnswers => knownAnswers + unknownAnswers;

  /// knownPercentage = knownAnswers / totalAnswers * 100 (0, если ответов нет).
  double get knownPercentage => percentage(knownAnswers, totalAnswers);

  StudySession withAnswer({required bool known}) => StudySession(
        id: id,
        deckId: deckId,
        startedAt: startedAt,
        completedAt: completedAt,
        totalCards: totalCards,
        knownAnswers: known ? knownAnswers + 1 : knownAnswers,
        unknownAnswers: known ? unknownAnswers : unknownAnswers + 1,
        masteredCards: masteredCards,
      );

  StudySession complete({required DateTime at, required int masteredCards}) =>
      StudySession(
        id: id,
        deckId: deckId,
        startedAt: startedAt,
        completedAt: at,
        totalCards: totalCards,
        knownAnswers: knownAnswers,
        unknownAnswers: unknownAnswers,
        masteredCards: masteredCards,
      );

  @override
  List<Object?> get props => [
        id,
        deckId,
        startedAt,
        completedAt,
        totalCards,
        knownAnswers,
        unknownAnswers,
        masteredCards,
      ];
}
