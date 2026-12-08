import '../entities/study_session.dart';

abstract interface class StudySessionRepository {
  /// Создаёт или перезаписывает сессию.
  Future<void> save(StudySession session);

  /// Бросает NotFoundException, если сессии нет.
  Future<StudySession> getById(String id);

  Future<List<StudySession>> getAll();

  Future<void> deleteByDeck(String deckId);
}
