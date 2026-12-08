import 'package:equatable/equatable.dart';

import '../../../flashcards/domain/entities/flashcard.dart';
import '../../domain/entities/study_session.dart';

sealed class StudyState extends Equatable {
  const StudyState();

  @override
  List<Object?> get props => [];
}

/// Обучение не начато.
class StudyInitial extends StudyState {
  const StudyInitial();
}

class StudyInProgress extends StudyState {
  const StudyInProgress({
    required this.session,
    required this.cards,
    required this.currentIndex,
    this.isSubmitting = false,
  });

  final StudySession session;
  final List<Flashcard> cards;
  final int currentIndex;

  /// Ответ обрабатывается — повторные нажатия игнорируются.
  final bool isSubmitting;

  Flashcard get currentCard => cards[currentIndex];
  int get knownAnswers => session.knownAnswers;
  int get unknownAnswers => session.unknownAnswers;

  /// Доля пройденных карточек в сессии (0..1).
  double get progress => cards.isEmpty ? 0 : currentIndex / cards.length;

  StudyInProgress copyWith({bool? isSubmitting}) => StudyInProgress(
        session: session,
        cards: cards,
        currentIndex: currentIndex,
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );

  @override
  List<Object?> get props => [session, cards, currentIndex, isSubmitting];
}

class StudyCompleted extends StudyState {
  const StudyCompleted(this.session);

  final StudySession session;

  @override
  List<Object?> get props => [session];
}

class StudyError extends StudyState {
  const StudyError(this.message, {this.isEmptyDeck = false, this.notFound = false});

  final String message;
  final bool isEmptyDeck;
  final bool notFound;

  @override
  List<Object?> get props => [message, isEmptyDeck, notFound];
}
