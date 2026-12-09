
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
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                AppStrings.themeTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.themeHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),

              _ThemeOption(
                title: AppStrings.themeSystem,
                icon: Icons.brightness_auto_rounded,
                selected: state.themeMode == AppThemeMode.system,
                onTap: () => _selectTheme(context, AppThemeMode.system),
              ),
              const SizedBox(height: 12),

              _ThemeOption(
                title: AppStrings.themeLight,
                icon: Icons.light_mode_rounded,
                selected: state.themeMode == AppThemeMode.light,
                onTap: () => _selectTheme(context, AppThemeMode.light),
              ),
              const SizedBox(height: 12),

              _ThemeOption(
                title: AppStrings.themeDark,
                icon: Icons.dark_mode_rounded,
                selected: state.themeMode == AppThemeMode.dark,
                onTap: () => _selectTheme(context, AppThemeMode.dark),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _selectTheme(
    BuildContext context,
    AppThemeMode mode,
  ) async {
    final error = await context.read<SettingsCubit>().setThemeMode(mode);

    if (error != null && context.mounted) {
      showMessage(context, error);
    }
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colors.primaryContainer.withValues(alpha: 0.65)
          : colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withValues(alpha: 0.6),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: colors.primary,
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: colors.primary,
                  size: 23,
                )
              else
                Icon(
                  Icons.circle_outlined,
                  color: colors.outlineVariant,
                  size: 23,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
