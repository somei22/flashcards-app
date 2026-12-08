import '../errors/app_exception.dart';
import '../strings/app_strings.dart';

/// Чистые функции валидации. Возвращают текст ошибки или null, если всё в порядке.
/// Используются и формами (ошибка у поля), и UseCase (валидация перед сохранением).
abstract final class Validators {
  static const deckTitleMax = 100;
  static const deckDescriptionMax = 500;
  static const cardSideMax = 1000;

  static String? deckTitle(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return AppStrings.errTitleEmpty;
    if (text.length > deckTitleMax) return AppStrings.errTitleTooLong;
    return null;
  }

  static String? deckDescription(String? value) {
    final text = (value ?? '').trim();
    if (text.length > deckDescriptionMax) return AppStrings.errDescriptionTooLong;
    return null;
  }

  static String? cardSide(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return AppStrings.errSideEmpty;
    if (text.length > cardSideMax) return AppStrings.errSideTooLong;
    return null;
  }

  /// Бросает [ValidationException], если [error] не null.
  static void check(String? error) {
    if (error != null) throw ValidationException(error);
  }
}
