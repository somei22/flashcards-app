import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../decks/domain/usecases/deck_usecases.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/usecases/flashcard_usecases.dart';
import 'flashcards_state.dart';

/// Карточки «текущей» колоды (той, чей экран открыт).
class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit({
    required GetDeckUseCase getDeck,
    required GetFlashcardsUseCase getFlashcards,
    required CreateFlashcardUseCase createFlashcard,
    required UpdateFlashcardUseCase updateFlashcard,
    required DeleteFlashcardUseCase deleteFlashcard,
  })  : _getDeck = getDeck,
        _getFlashcards = getFlashcards,
        _createFlashcard = createFlashcard,
        _updateFlashcard = updateFlashcard,
        _deleteFlashcard = deleteFlashcard,
        super(const FlashcardsInitial());

  final GetDeckUseCase _getDeck;
  final GetFlashcardsUseCase _getFlashcards;
  final CreateFlashcardUseCase _createFlashcard;
  final UpdateFlashcardUseCase _updateFlashcard;
  final DeleteFlashcardUseCase _deleteFlashcard;

  String? _deckId;

  String? get currentDeckId => _deckId;

  Future<void> load(String deckId) async {
    final sameDeck = _deckId == deckId;
    _deckId = deckId;
    final hasData = state is FlashcardsLoaded || state is FlashcardsEmpty;
    if (!(sameDeck && hasData)) emit(const FlashcardsLoading());
    try {
      final deck = await _getDeck(deckId);
      final cards = await _getFlashcards(deckId);
      emit(cards.isEmpty
          ? FlashcardsEmpty(deck)
          : FlashcardsLoaded(deck: deck, cards: cards));
    } catch (e) {
      emit(FlashcardsError(errorMessage(e), notFound: e is NotFoundException));
    }
  }

  /// Перечитывает текущую колоду (например, после обучения изменился прогресс).
  Future<void> refresh() async {
    final id = _deckId;
    if (id != null) await load(id);
  }

  /// Ищет карточку в уже загруженном списке (для экрана редактирования).
  Flashcard? findCard(String deckId, String cardId) {
    final s = state;
    if (s is! FlashcardsLoaded || s.deck.id != deckId) return null;
    for (final card in s.cards) {
      if (card.id == cardId) return card;
    }
    return null;
  }

  Future<String?> create({
    required String deckId,
    required String front,
    required String back,
  }) =>
      _run(deckId, () => _createFlashcard(deckId: deckId, front: front, back: back));

  Future<String?> update({
    required String deckId,
    required String cardId,
    required String front,
    required String back,
  }) =>
      _run(deckId, () => _updateFlashcard(id: cardId, front: front, back: back));

  Future<String?> delete({required String deckId, required String cardId}) =>
      _run(deckId, () => _deleteFlashcard(cardId));

  Future<String?> _run(String deckId, Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e) {
      return errorMessage(e);
    }
    await load(deckId);
    return null;
  }
}
