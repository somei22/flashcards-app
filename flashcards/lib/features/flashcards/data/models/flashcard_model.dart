import '../../domain/entities/flashcard.dart';

class FlashcardModel {
  const FlashcardModel({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    required this.knownCount,
    required this.unknownCount,
    required this.consecutiveKnownCount,
    required this.isMastered,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FlashcardModel.fromEntity(Flashcard c) => FlashcardModel(
        id: c.id,
        deckId: c.deckId,
        front: c.front,
        back: c.back,
        knownCount: c.knownCount,
        unknownCount: c.unknownCount,
        consecutiveKnownCount: c.consecutiveKnownCount,
        isMastered: c.isMastered,
        createdAt: c.createdAt,
        updatedAt: c.updatedAt,
      );

  factory FlashcardModel.fromMap(Map<dynamic, dynamic> map) => FlashcardModel(
        id: map['id'] as String,
        deckId: map['deckId'] as String,
        front: map['front'] as String,
        back: map['back'] as String,
        knownCount: (map['knownCount'] as int?) ?? 0,
        unknownCount: (map['unknownCount'] as int?) ?? 0,
        consecutiveKnownCount: (map['consecutiveKnownCount'] as int?) ?? 0,
        isMastered: (map['isMastered'] as bool?) ?? false,
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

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

  Map<String, dynamic> toMap() => {
        'id': id,
        'deckId': deckId,
        'front': front,
        'back': back,
        'knownCount': knownCount,
        'unknownCount': unknownCount,
        'consecutiveKnownCount': consecutiveKnownCount,
        'isMastered': isMastered,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  Flashcard toEntity() => Flashcard(
        id: id,
        deckId: deckId,
        front: front,
        back: back,
        knownCount: knownCount,
        unknownCount: unknownCount,
        consecutiveKnownCount: consecutiveKnownCount,
        isMastered: isMastered,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
