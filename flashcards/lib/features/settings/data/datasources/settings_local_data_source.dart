import 'package:hive/hive.dart';

import '../../../../core/errors/storage_guard.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._box);

  static const _themeModeKey = 'themeMode';

  final Box<String> _box;

  Future<String?> getThemeMode() => guardStorage(() async => _box.get(_themeModeKey));

  Future<void> setThemeMode(String value) =>
      guardStorage(() => _box.put(_themeModeKey, value));
}
