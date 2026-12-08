import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/decks/presentation/cubit/decks_cubit.dart';
import 'features/flashcards/presentation/cubit/flashcards_cubit.dart';

class FlashcardsApp extends StatefulWidget {
  const FlashcardsApp({super.key});

  @override
  State<FlashcardsApp> createState() => _FlashcardsAppState();
}

class _FlashcardsAppState extends State<FlashcardsApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DecksCubit>.value(value: sl<DecksCubit>()..load()),
        BlocProvider<FlashcardsCubit>.value(value: sl<FlashcardsCubit>()),
      ],
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system, // TODO(этап 3): выбор темы в настройках
        routerConfig: _router,
      ),
    );
  }
}
