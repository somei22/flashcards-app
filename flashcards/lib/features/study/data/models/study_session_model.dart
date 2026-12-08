import '../../domain/entities/study_session.dart';

class StudySessionModel {
  const StudySessionModel({
    required this.id,
    required this.deckId,
    required this.startedAt,
    required this.completedAt,
    required this.totalCards,
    required this.knownAnswers,
    required this.unknownAnswers,
    required this.masteredCards,
  });

  factory StudySessionModel.fromEntity(StudySession s) => StudySessionModel(
        id: s.id,
        deckId: s.deckId,
        startedAt: s.startedAt,
        completedAt: s.completedAt,
        totalCards: s.totalCards,
        knownAnswers: s.knownAnswers,
        unknownAnswers: s.unknownAnswers,
        masteredCards: s.masteredCards,
      );

  factory StudySessionModel.fromMap(Map<dynamic, dynamic> map) {
    final completed = map['completedAt'] as String?;
    return StudySessionModel(
      id: map['id'] as String,
      deckId: map['deckId'] as String,
      startedAt: DateTime.parse(map['startedAt'] as String),
      completedAt: completed == null ? null : DateTime.parse(completed),
      totalCards: (map['totalCards'] as int?) ?? 0,
      knownAnswers: (map['knownAnswers'] as int?) ?? 0,
      unknownAnswers: (map['unknownAnswers'] as int?) ?? 0,
      masteredCards: (map['masteredCards'] as int?) ?? 0,
    );
  }

  final String id;
  final String deckId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int totalCards;
  final int knownAnswers;
  final int unknownAnswers;
  final int masteredCards;

  Map<String, dynamic> toMap() => {
        'id': id,
        'deckId': deckId,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'totalCards': totalCards,
        'knownAnswers': knownAnswers,
        'unknownAnswers': unknownAnswers,
        'masteredCards': masteredCards,
      };

  StudySession toEntity() => StudySession(
        id: id,
        deckId: deckId,
        startedAt: startedAt,
        completedAt: completedAt,
        totalCards: totalCards,
        knownAnswers: knownAnswers,
        unknownAnswers: unknownAnswers,
        masteredCards: masteredCards,
      );
}
