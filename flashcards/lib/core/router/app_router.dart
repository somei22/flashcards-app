import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/decks/presentation/pages/deck_form_page.dart';
import '../../features/decks/presentation/pages/home_page.dart';
import '../../features/flashcards/presentation/pages/card_form_page.dart';
import '../../features/flashcards/presentation/pages/deck_page.dart';
import '../strings/app_strings.dart';
import '../widgets/common_widgets.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: '/',
      // Несуществующий маршрут: понятная ошибка и возврат на главный экран.
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(),
        body: const ErrorView(message: AppStrings.errPageNotFound),
      ),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomePage()),
        // Статический путь стоит выше параметрического /decks/:deckId.
        GoRoute(path: '/decks/create', builder: (_, __) => const DeckFormPage()),
        GoRoute(
          path: '/decks/:deckId',
          builder: (_, s) => DeckPage(deckId: s.pathParameters['deckId']!),
        ),
        GoRoute(
          path: '/decks/:deckId/edit',
          builder: (_, s) => DeckFormPage(deckId: s.pathParameters['deckId']),
        ),
        GoRoute(
          path: '/decks/:deckId/cards/create',
          builder: (_, s) => CardFormPage(deckId: s.pathParameters['deckId']!),
        ),
        GoRoute(
          path: '/decks/:deckId/cards/:cardId/edit',
          builder: (_, s) => CardFormPage(
            deckId: s.pathParameters['deckId']!,
            cardId: s.pathParameters['cardId'],
          ),
        ),
        // TODO(этап 2): режим обучения и результаты сессии.
        GoRoute(
          path: '/decks/:deckId/study',
          builder: (_, __) => const _Placeholder(title: 'Обучение'),
        ),
        GoRoute(
          path: '/study/:sessionId/results',
          builder: (_, __) => const _Placeholder(title: 'Результаты'),
        ),
        // TODO(этап 3): статистика.
        GoRoute(
          path: '/statistics',
          builder: (_, __) => const _Placeholder(title: AppStrings.statistics),
        ),
      ],
    );

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const MessageView(
          icon: Icons.construction_outlined,
          title: AppStrings.comingSoon,
        ),
      );
}
