import 'package:hive/hive.dart';

import '../../../../core/errors/storage_guard.dart';
import '../models/deck_model.dart';

/// Единственное место, которое знает про Hive Box колод.
class DeckLocalDataSource {
  const DeckLocalDataSource(this._box);

  final Box<Map> _box;

  Future<List<DeckModel>> getAll() => guardStorage(
        () async => _box.values.map(DeckModel.fromMap).toList(),
      );

  Future<DeckModel?> getById(String id) => guardStorage(() async {
        final map = _box.get(id);
        return map == null ? null : DeckModel.fromMap(map);
      });

  Future<void> put(DeckModel model) =>
      guardStorage(() => _box.put(model.id, model.toMap()));

  Future<bool> delete(String id) => guardStorage(() async {
        if (!_box.containsKey(id)) return false;
        await _box.delete(id);
        return true;
      });
}
