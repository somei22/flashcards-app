import '../entities/app_theme_mode.dart';

abstract interface class SettingsRepository {
  /// По умолчанию — [AppThemeMode.system].
  Future<AppThemeMode> getThemeMode();

  Future<void> setThemeMode(AppThemeMode mode);
}
