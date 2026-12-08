import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/usecases/settings_usecases.dart';

class SettingsState extends Equatable {
  const SettingsState({this.themeMode = AppThemeMode.system});

  final AppThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required GetThemeModeUseCase getThemeMode,
    required SetThemeModeUseCase setThemeMode,
  })  : _getThemeMode = getThemeMode,
        _setThemeMode = setThemeMode,
        super(const SettingsState());

  final GetThemeModeUseCase _getThemeMode;
  final SetThemeModeUseCase _setThemeMode;

  /// Читает сохранённый режим. При ошибке остаётся системная тема.
  Future<void> load() async {
    try {
      emit(SettingsState(themeMode: await _getThemeMode()));
    } catch (_) {
      emit(const SettingsState());
    }
  }

  /// Применяет режим сразу и сохраняет его. Возвращает текст ошибки или null.
  Future<String?> setThemeMode(AppThemeMode mode) async {
    final previous = state;
    emit(SettingsState(themeMode: mode));
    try {
      await _setThemeMode(mode);
      return null;
    } catch (e) {
      emit(previous);
      return errorMessage(e);
    }
  }
}
