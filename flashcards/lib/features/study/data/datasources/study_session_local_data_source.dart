import 'package:hive/hive.dart';

import '../../../../core/errors/storage_guard.dart';
import '../models/study_session_model.dart';

class StudySessionLocalDataSource {
  const StudySessionLocalDataSource(this._box);

  final Box<Map> _box;

  Future<List<StudySessionModel>> getAll() => guardStorage(
        () async => _box.values.map(StudySessionModel.fromMap).toList(),
      );

  Future<StudySessionModel?> getById(String id) => guardStorage(() async {
        final map = _box.get(id);
        return map == null ? null : StudySessionModel.fromMap(map);
      });

  Future<void> put(StudySessionModel model) =>
      guardStorage(() => _box.put(model.id, model.toMap()));

  Future<void> deleteByDeck(String deckId) => guardStorage(() async {
        final keys = _box.keys
            .where((key) => _box.get(key)?['deckId'] == deckId)
            .toList();
        await _box.deleteAll(keys);
      });
}
