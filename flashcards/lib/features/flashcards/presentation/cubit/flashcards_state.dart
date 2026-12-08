import 'package:equatable/equatable.dart';

import '../../../decks/domain/entities/deck.dart';
import '../../domain/entities/flashcard.dart';

sealed class FlashcardsState extends Equatable {
  const FlashcardsState();

  @override
  List<Object?> get props => [];
}

class FlashcardsInitial extends FlashcardsState {
  const FlashcardsInitial();
}

class FlashcardsLoading extends FlashcardsState {
  const FlashcardsLoading();
}

class FlashcardsEmpty extends FlashcardsState {
  const FlashcardsEmpty(this.deck);

  final Deck deck;

  @override
  List<Object?> get props => [deck];
}

class FlashcardsLoaded extends FlashcardsState {
  const FlashcardsLoaded({required this.deck, required this.cards});

  final Deck deck;
  final List<Flashcard> cards;

  int get masteredCount => cards.where((c) => c.isMastered).length;

  @override
  List<Object?> get props => [deck, cards];
}

class FlashcardsError extends FlashcardsState {
  const FlashcardsError(this.message, {this.notFound = false});

  final String message;
  final bool notFound;

  @override
  List<Object?> get props => [message, notFound];
}
