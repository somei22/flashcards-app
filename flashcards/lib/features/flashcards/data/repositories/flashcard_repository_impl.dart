import '../../../../core/errors/app_exception.dart';
import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../datasources/flashcard_local_data_source.dart';
import '../models/flashcard_model.dart';

class FlashcardRepositoryImpl implements FlashcardRepository {
  const FlashcardRepositoryImpl(this._source);

  final FlashcardLocalDataSource _source;

  @override
  Future<List<Flashcard>> getAll() async =>
      (await _source.getAll()).map((m) => m.toEntity()).toList();

  @override
  Future<List<Flashcard>> getByDeck(String deckId) async =>
      (await _source.getByDeck(deckId)).map((m) => m.toEntity()).toList();

  @override
  Future<Flashcard> getById(String id) async {
    final model = await _source.getById(id);
    if (model == null) throw const NotFoundException(AppStrings.errCardNotFound);
    return model.toEntity();
  }

  @override
  Future<void> create(Flashcard card) => _source.put(FlashcardModel.fromEntity(card));

  @override
  Future<void> update(Flashcard card) async {
    if (await _source.getById(card.id) == null) {
      throw const NotFoundException(AppStrings.errCardNotFound);
    }
    await _source.put(FlashcardModel.fromEntity(card));
  }

  @override
  Future<void> delete(String id) async {
    final deleted = await _source.delete(id);
    if (!deleted) throw const NotFoundException(AppStrings.errCardNotFound);
  }

  @override
  Future<void> deleteByDeck(String deckId) => _source.deleteByDeck(deckId);
}
