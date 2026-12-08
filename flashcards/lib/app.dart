import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/decks/presentation/cubit/decks_cubit.dart';
import 'features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'features/settings/domain/entities/app_theme_mode.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/statistics/presentation/cubit/statistics_cubit.dart';
import 'features/study/presentation/cubit/study_cubit.dart';
import 'features/study/presentation/cubit/study_state.dart';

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
        BlocProvider<StudyCubit>.value(value: sl<StudyCubit>()),
        BlocProvider<StatisticsCubit>.value(value: sl<StatisticsCubit>()),
        BlocProvider<SettingsCubit>.value(value: sl<SettingsCubit>()),
      ],
      // Обучение меняет прогресс карточек: обновляем списки колод и карточек,
      // когда сессия завершена или прервана после части ответов.
      child: BlocListener<StudyCubit, StudyState>(
        listenWhen: (prev, current) =>
            current is StudyCompleted ||
            (prev is StudyInProgress && current is StudyInitial),
        listener: (context, _) {
          context.read<DecksCubit>().load();
          context.read<FlashcardsCubit>().refresh();
        },
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) => MaterialApp.router(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: switch (settings.themeMode) {
              AppThemeMode.system => ThemeMode.system,
              AppThemeMode.light => ThemeMode.light,
              AppThemeMode.dark => ThemeMode.dark,
            },
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
