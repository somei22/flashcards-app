import '../../../../core/errors/app_exception.dart';
import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/deck.dart';
import '../../domain/repositories/deck_repository.dart';
import '../datasources/deck_local_data_source.dart';
import '../models/deck_model.dart';

class DeckRepositoryImpl implements DeckRepository {
  const DeckRepositoryImpl(this._source);

  final DeckLocalDataSource _source;

  @override
  Future<List<Deck>> getDecks() async =>
      (await _source.getAll()).map((m) => m.toEntity()).toList();

  @override
  Future<Deck> getDeck(String id) async {
    final model = await _source.getById(id);
    if (model == null) throw const NotFoundException(AppStrings.errDeckNotFound);
    return model.toEntity();
  }

  @override
  Future<void> createDeck(Deck deck) => _source.put(DeckModel.fromEntity(deck));

  @override
  Future<void> updateDeck(Deck deck) async {
    if (await _source.getById(deck.id) == null) {
      throw const NotFoundException(AppStrings.errDeckNotFound);
    }
    await _source.put(DeckModel.fromEntity(deck));
  }

  @override
  Future<void> deleteDeck(String id) async {
    final deleted = await _source.delete(id);
    if (!deleted) throw const NotFoundException(AppStrings.errDeckNotFound);
  }
}
