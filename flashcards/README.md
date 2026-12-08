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
- [ ] Этап 2: режим обучения, сессии, результаты
- [ ] Этап 3: статистика, настройки (тема), тесты, история сессий
