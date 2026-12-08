import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../decks/domain/repositories/deck_repository.dart';
import '../../../flashcards/domain/entities/flashcard.dart';
import '../../../flashcards/domain/repositories/flashcard_repository.dart';
import '../entities/study_session.dart';
import '../repositories/study_session_repository.dart';

class StudyStart {
  const StudyStart({required this.session, required this.cards});

  final StudySession session;
  final List<Flashcard> cards;
}

class AnswerResult {
  const AnswerResult({required this.session, required this.card});

  final StudySession session;
  final Flashcard card;
}

/// Формирует сессию: все карточки колоды, каждая ровно один раз.
/// Сессия сохраняется только при завершении, поэтому досрочный выход
/// не попадает в статистику.
class StartStudySessionUseCase {
  StartStudySessionUseCase(this._decks, this._cards, this._uuid, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DeckRepository _decks;
  final FlashcardRepository _cards;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Future<StudyStart> call(String deckId) async {
    await _decks.getDeck(deckId); // NotFoundException, если колоды нет
    final cards = [...await _cards.getByDeck(deckId)]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (cards.isEmpty) throw const ValidationException(AppStrings.errDeckEmpty);

    final session = StudySession(
      id: _uuid.v4(),
      deckId: deckId,
      startedAt: _clock(),
      totalCards: cards.length,
    );
    return StudyStart(session: session, cards: cards);
  }
}

/// Обрабатывает ответ: обновляет прогресс карточки в хранилище
/// (сохраняется сразу, даже при досрочном выходе) и счётчики сессии.
class SubmitCardAnswerUseCase {
  const SubmitCardAnswerUseCase(this._cards);

  final FlashcardRepository _cards;

  Future<AnswerResult> call({
    required StudySession session,
    required String cardId,
    required bool known,
  }) async {
    final card = await _cards.getById(cardId);
    final updated = card.applyAnswer(known: known);
    await _cards.update(updated);
    return AnswerResult(session: session.withAnswer(known: known), card: updated);
  }
}

class CompleteStudySessionUseCase {
  CompleteStudySessionUseCase(this._sessions, this._cards, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final StudySessionRepository _sessions;
  final FlashcardRepository _cards;
  final DateTime Function() _clock;

  Future<StudySession> call(StudySession session) async {
    final cards = await _cards.getByDeck(session.deckId);
    final mastered = cards.where((c) => c.isMastered).length;
    final done = session.complete(at: _clock(), masteredCards: mastered);
    await _sessions.save(done);
    return done;
  }
}

class GetStudyResultsUseCase {
  const GetStudyResultsUseCase(this._sessions);

  final StudySessionRepository _sessions;

  Future<StudySession> call(String sessionId) async {
    final session = await _sessions.getById(sessionId);
    if (!session.isCompleted) {
      throw const NotFoundException(AppStrings.errSessionNotFound);
    }
    return session;
  }
}
