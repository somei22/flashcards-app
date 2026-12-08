import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/usecases/study_usecases.dart';
import 'study_state.dart';

class StudyCubit extends Cubit<StudyState> {
  StudyCubit({
    required StartStudySessionUseCase startSession,
    required SubmitCardAnswerUseCase submitAnswer,
    required CompleteStudySessionUseCase completeSession,
    required GetStudyResultsUseCase getResults,
  })  : _startSession = startSession,
        _submitAnswer = submitAnswer,
        _completeSession = completeSession,
        _getResults = getResults,
        super(const StudyInitial());

  final StartStudySessionUseCase _startSession;
  final SubmitCardAnswerUseCase _submitAnswer;
  final CompleteStudySessionUseCase _completeSession;
  final GetStudyResultsUseCase _getResults;

  Future<void> start(String deckId) async {
    emit(const StudyInitial()); // сбрасываем остатки прошлой сессии
    try {
      final start = await _startSession(deckId);
      emit(StudyInProgress(session: start.session, cards: start.cards, currentIndex: 0));
    } catch (e) {
      emit(StudyError(
        errorMessage(e),
        isEmptyDeck: e is ValidationException,
        notFound: e is NotFoundException,
      ));
    }
  }

  /// Фиксирует ответ и переходит к следующей карточке или завершает сессию.
  Future<void> answer({required bool known}) async {
    final current = state;
    if (current is! StudyInProgress || current.isSubmitting) return;

    emit(current.copyWith(isSubmitting: true));
    try {
      final result = await _submitAnswer(
        session: current.session,
        cardId: current.currentCard.id,
        known: known,
      );
      final next = current.currentIndex + 1;
      if (next >= current.cards.length) {
        emit(StudyCompleted(await _completeSession(result.session)));
      } else {
        emit(StudyInProgress(
          session: result.session,
          cards: current.cards,
          currentIndex: next,
        ));
      }
    } catch (e) {
      emit(StudyError(errorMessage(e), notFound: e is NotFoundException));
    }
  }

  /// Досрочный выход. Уже сохранённые ответы остаются, сессия не сохраняется.
  void exit() => emit(const StudyInitial());

  /// Результаты сохранённой сессии (экран результатов).
  Future<void> loadResults(String sessionId) async {
    final current = state;
    if (current is StudyCompleted && current.session.id == sessionId) return;
    try {
      emit(StudyCompleted(await _getResults(sessionId)));
    } catch (e) {
      emit(StudyError(errorMessage(e), notFound: e is NotFoundException));
    }
  }
}
