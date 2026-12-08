import 'package:hive/hive.dart';

import '../../../../core/errors/storage_guard.dart';
import '../models/flashcard_model.dart';

/// Единственное место, которое знает про Hive Box карточек.
class FlashcardLocalDataSource {
  const FlashcardLocalDataSource(this._box);

  final Box<Map> _box;

  Future<List<FlashcardModel>> getAll() => guardStorage(
        () async => _box.values.map(FlashcardModel.fromMap).toList(),
      );

  Future<List<FlashcardModel>> getByDeck(String deckId) => guardStorage(
        () async => _box.values
            .where((m) => m['deckId'] == deckId)
            .map(FlashcardModel.fromMap)
            .toList(),
      );

  Future<FlashcardModel?> getById(String id) => guardStorage(() async {
        final map = _box.get(id);
        return map == null ? null : FlashcardModel.fromMap(map);
      });

  Future<void> put(FlashcardModel model) =>
      guardStorage(() => _box.put(model.id, model.toMap()));

  Future<bool> delete(String id) => guardStorage(() async {
        if (!_box.containsKey(id)) return false;
        await _box.delete(id);
        return true;
      });

  Future<void> deleteByDeck(String deckId) => guardStorage(() async {
        final keys = _box.keys
            .where((key) => _box.get(key)?['deckId'] == deckId)
            .toList();
        await _box.deleteAll(keys);
      });
}
