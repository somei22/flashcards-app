import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../cubit/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(AppStrings.themeTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<AppThemeMode>(
              segments: const [
                ButtonSegment(
                  value: AppThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text(AppStrings.themeSystem),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text(AppStrings.themeLight),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text(AppStrings.themeDark),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (selection) async {
                final error =
                    await context.read<SettingsCubit>().setThemeMode(selection.first);
                if (error != null && context.mounted) showMessage(context, error);
              },
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.themeHint,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
