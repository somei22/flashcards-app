import '../strings/app_strings.dart';

/// Базовое исключение приложения. Сообщение предназначено для показа пользователю.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Данные не прошли валидацию.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Колода, карточка или сессия не найдены.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Ошибка чтения или записи локального хранилища.
class StorageException extends AppException {
  const StorageException([super.message = AppStrings.errStorage]);
}

/// Единая точка превращения любой ошибки в понятный текст.
String errorMessage(Object error) =>
    error is AppException ? error.message : AppStrings.errUnknown;
