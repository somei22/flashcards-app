import 'app_exception.dart';

/// Оборачивает операции с хранилищем: любые сбои Hive превращаются
/// в [StorageException], а приложение не падает.
Future<T> guardStorage<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on AppException {
    rethrow;
  } catch (_) {
    throw const StorageException();
  }
}
