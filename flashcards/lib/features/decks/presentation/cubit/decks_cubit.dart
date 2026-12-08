import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/deck.dart';
import '../../domain/usecases/deck_usecases.dart';
import 'decks_state.dart';

class DecksCubit extends Cubit<DecksState> {
  DecksCubit({
    required GetDecksUseCase getDecks,
    required GetDeckUseCase getDeck,
    required CreateDeckUseCase createDeck,
    required UpdateDeckUseCase updateDeck,
    required DeleteDeckUseCase deleteDeck,
  })  : _getDecks = getDecks,
        _getDeck = getDeck,
        _createDeck = createDeck,
        _updateDeck = updateDeck,
        _deleteDeck = deleteDeck,
        super(const DecksInitial());

  final GetDecksUseCase _getDecks;
  final GetDeckUseCase _getDeck;
  final CreateDeckUseCase _createDeck;
  final UpdateDeckUseCase _updateDeck;
  final DeleteDeckUseCase _deleteDeck;

  Future<void> load() async {
    // Не мигаем индикатором, если список уже на экране.
    if (state is! DecksLoaded) emit(const DecksLoading());
    try {
      final decks = await _getDecks();
      emit(decks.isEmpty ? const DecksEmpty() : DecksLoaded(decks));
    } catch (e) {
      emit(DecksError(errorMessage(e)));
    }
  }

  /// Бросает исключение, если колоды нет (для экрана редактирования).
  Future<Deck> getDeck(String id) => _getDeck(id);

  /// Операции возвращают текст ошибки или null при успехе; список обновляется сам.
  Future<String?> create({required String title, required String description}) =>
      _run(() => _createDeck(title: title, description: description));

  Future<String?> update({
    required String id,
    required String title,
    required String description,
  }) =>
      _run(() => _updateDeck(id: id, title: title, description: description));

  Future<String?> delete(String id) => _run(() => _deleteDeck(id));

  Future<String?> _run(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e) {
      return errorMessage(e);
    }
    await load();
    return null;
  }
}
