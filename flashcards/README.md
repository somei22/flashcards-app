# Flashcards

Мобильное приложение для изучения материала с помощью флеш-карточек (Flutter, Android).

## Запуск

Папка `android/` не входит в репозиторий — её создаёт Flutter:

```bash
flutter create --platforms=android --project-name flashcards tmp_project
cp -r tmp_project/android ./android
rm -rf tmp_project
flutter pub get
flutter analyze
flutter test
flutter run
```

Нужен Flutter ≥ 3.22 (используется `PopScope.onPopInvokedWithResult`).
В `android/app/build.gradle` задайте `minSdk` под используемые пакеты (обычно 21+).

## Статус

- [x] Этап 1: core, колоды, карточки
- [x] Этап 2: режим обучения, сессии, результаты
- [x] Этап 3: статистика с историей сессий, настройки (тема), тесты

## Тесты

```bash
flutter test                                  # unit, Cubit, Data (Hive во временной папке), widget
flutter test integration_test/app_test.dart   # сквозной сценарий, нужен эмулятор/устройство
```
