import 'package:equatable/equatable.dart';

import '../../domain/entities/deck_summary.dart';

sealed class DecksState extends Equatable {
  const DecksState();

  @override
  List<Object?> get props => [];
}

class DecksInitial extends DecksState {
  const DecksInitial();
}

class DecksLoading extends DecksState {
  const DecksLoading();
}

class DecksEmpty extends DecksState {
  const DecksEmpty();
}

class DecksLoaded extends DecksState {
  const DecksLoaded(this.decks);

  final List<DeckSummary> decks;

  @override
  List<Object?> get props => [decks];
}

class DecksError extends DecksState {
  const DecksError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
