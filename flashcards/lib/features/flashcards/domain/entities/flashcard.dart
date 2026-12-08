import 'package:equatable/equatable.dart';

class Flashcard extends Equatable {
  const Flashcard({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    this.knownCount = 0,
    this.unknownCount = 0,
    this.consecutiveKnownCount = 0,
    this.isMastered = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Сколько ответов «Знаю» подряд нужно для освоения карточки.
  static const masteryThreshold = 3;

  final String id;
  final String deckId;
  final String front;
  final String back;
  final int knownCount;
  final int unknownCount;
  final int consecutiveKnownCount;
  final bool isMastered;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Применяет ответ пользователя и возвращает новую карточку.
  /// «Знаю»: +knownCount, +consecutiveKnownCount, при достижении порога — освоена.
  /// «Не знаю»: +unknownCount, серия обнуляется, статус освоения снимается.
  /// Содержимое и updatedAt не меняются.
  Flashcard applyAnswer({required bool known}) {
    if (known) {
      final streak = consecutiveKnownCount + 1;
      return copyWith(
        knownCount: knownCount + 1,
        consecutiveKnownCount: streak,
        isMastered: streak >= masteryThreshold ? true : isMastered,
      );
    }
    return copyWith(
      unknownCount: unknownCount + 1,
      consecutiveKnownCount: 0,
      isMastered: false,
    );
  }

  Flashcard copyWith({
    String? front,
    String? back,
    int? knownCount,
    int? unknownCount,
    int? consecutiveKnownCount,
    bool? isMastered,
    DateTime? updatedAt,
  }) =>
      Flashcard(
        id: id,
        deckId: deckId,
        front: front ?? this.front,
        back: back ?? this.back,
        knownCount: knownCount ?? this.knownCount,
        unknownCount: unknownCount ?? this.unknownCount,
        consecutiveKnownCount: consecutiveKnownCount ?? this.consecutiveKnownCount,
        isMastered: isMastered ?? this.isMastered,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => [
        id,
        deckId,
        front,
        back,
        knownCount,
        unknownCount,
        consecutiveKnownCount,
        isMastered,
        createdAt,
        updatedAt,
      ];
}
