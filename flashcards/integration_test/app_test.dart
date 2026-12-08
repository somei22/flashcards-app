import 'package:flashcards/app.dart';
import 'package:flashcards/core/di/injection.dart';
import 'package:flashcards/core/strings/app_strings.dart';
import 'package:flashcards/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _boot(WidgetTester tester) async {
  await sl.reset();
  await configureDependencies();
  await sl<SettingsCubit>().load();
  await tester.pumpWidget(const FlashcardsApp());
  await tester.pumpAndSettle();
}

Future<void> _addCard(WidgetTester tester, String front, String back) async {
  await tester.tap(find.text(AppStrings.addCard));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), front);
  await tester.enterText(find.byType(TextFormField).at(1), back);
  await tester.tap(find.text(AppStrings.save));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('создание → карточки → обучение → результаты → перезапуск', (tester) async {
    await Hive.initFlutter();
    for (final box in [
      HiveBoxes.decks,
      HiveBoxes.flashcards,
      HiveBoxes.sessions,
      HiveBoxes.settings,
    ]) {
      await Hive.deleteBoxFromDisk(box);
    }

    await _boot(tester);

    // Колода
    expect(find.text(AppStrings.emptyDecksTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.createFirstDeck));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Тест');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    // Карточки
    await tester.tap(find.text('Тест'));
    await tester.pumpAndSettle();
    await _addCard(tester, 'Q1', 'A1');
    await _addCard(tester, 'Q2', 'A2');
    await _addCard(tester, 'Q3', 'A3');

    // Обучение: на все три «Знаю»
    await tester.tap(find.text(AppStrings.startStudy));
    await tester.pumpAndSettle();
    for (final front in ['Q1', 'Q2', 'Q3']) {
      await tester.tap(find.text(front));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.know));
      await tester.pumpAndSettle();
    }

    // Результаты
    expect(find.text(AppStrings.resultsTitle), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.text(AppStrings.toHome));
    await tester.pumpAndSettle();

    // Перезапуск приложения
    await tester.pumpWidget(const SizedBox());
    await Hive.close();
    await _boot(tester);

    // Данные и история сохранились
    expect(find.text('Тест'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.sessionHistory), findsOneWidget);
    expect(find.text('100%'), findsWidgets);
  });
}
