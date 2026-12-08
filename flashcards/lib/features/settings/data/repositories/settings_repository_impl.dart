import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._source);

  final SettingsLocalDataSource _source;

  @override
  Future<AppThemeMode> getThemeMode() async {
    final stored = await _source.getThemeMode();
    for (final mode in AppThemeMode.values) {
      if (mode.name == stored) return mode;
    }
    return AppThemeMode.system; // нет значения или оно повреждено
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) => _source.setThemeMode(mode.name);
}
