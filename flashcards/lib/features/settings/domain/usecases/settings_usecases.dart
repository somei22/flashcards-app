import '../entities/app_theme_mode.dart';
import '../repositories/settings_repository.dart';

class GetThemeModeUseCase {
  const GetThemeModeUseCase(this._settings);

  final SettingsRepository _settings;

  Future<AppThemeMode> call() => _settings.getThemeMode();
}

class SetThemeModeUseCase {
  const SetThemeModeUseCase(this._settings);

  final SettingsRepository _settings;

  Future<void> call(AppThemeMode mode) => _settings.setThemeMode(mode);
}
