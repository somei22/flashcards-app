import '../../../../core/errors/app_exception.dart';
import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/study_session.dart';
import '../../domain/repositories/study_session_repository.dart';
import '../datasources/study_session_local_data_source.dart';
import '../models/study_session_model.dart';

class StudySessionRepositoryImpl implements StudySessionRepository {
  const StudySessionRepositoryImpl(this._source);

  final StudySessionLocalDataSource _source;

  @override
  Future<void> save(StudySession session) =>
      _source.put(StudySessionModel.fromEntity(session));

  @override
  Future<StudySession> getById(String id) async {
    final model = await _source.getById(id);
    if (model == null) throw const NotFoundException(AppStrings.errSessionNotFound);
    return model.toEntity();
  }

  @override
  Future<List<StudySession>> getAll() async =>
      (await _source.getAll()).map((m) => m.toEntity()).toList();

  @override
  Future<void> deleteByDeck(String deckId) => _source.deleteByDeck(deckId);
}
