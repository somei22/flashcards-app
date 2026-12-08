import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/plural.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/statistics.dart';
import '../cubit/statistics_cubit.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<StatisticsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.statistics)),
      body: BlocBuilder<StatisticsCubit, StatisticsState>(
        builder: (context, state) => switch (state) {
          StatisticsInitial() || StatisticsLoading() =>
            const Center(child: CircularProgressIndicator()),
          StatisticsError(:final message) => ErrorView(
              message: message,
              actionLabel: AppStrings.retry,
              onAction: () => context.read<StatisticsCubit>().load(),
            ),
          StatisticsLoaded(:final statistics) when statistics.totalDecks == 0 =>
            const MessageView(
              icon: Icons.bar_chart_outlined,
              title: AppStrings.noStatsTitle,
              message: AppStrings.noStatsMessage,
            ),
          StatisticsLoaded(:final statistics) => _Content(stats: statistics),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.stats});

  final AppStatistics stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () => context.read<StatisticsCubit>().load(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryGrid(stats: stats),
          const SizedBox(height: 24),
          Text(AppStrings.byDecks, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final deck in stats.decks) ...[
            _DeckProgress(deck: deck),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Text(AppStrings.sessionHistory, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (stats.history.isEmpty)
            Text(
              AppStrings.noSessionsYet,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            for (final item in stats.history) ...[
              _HistoryTile(item: item),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.stats});

  final AppStatistics stats;

  @override
  Widget build(BuildContext context) {
    final items = <(String, int)>[
      (AppStrings.statDecks, stats.totalDecks),
      (AppStrings.statCards, stats.totalCards),
      (AppStrings.statMastered, stats.masteredCards),
      (AppStrings.statToReview, stats.cardsToReview),
      (AppStrings.statKnown, stats.knownAnswers),
      (AppStrings.statUnknown, stats.unknownAnswers),
      (AppStrings.statSessions, stats.completedSessions),
      (AppStrings.statViewed, stats.viewedCards),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, value) in items)
              SizedBox(width: width, child: _StatTile(label: label, value: value)),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckProgress extends StatelessWidget {
  const _DeckProgress({required this.deck});

  final DeckStatistics deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    deck.title,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text('${deck.masteryPercentage.toStringAsFixed(0)}%'),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: deck.masteryPercentage / 100,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${cardsCount(deck.totalCards)} · ${AppStrings.mastered} ${deck.masteredCards}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final SessionHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final s = item.session;
    return Card(
      child: ListTile(
        onTap: () => context.push('/study/${s.id}/results'),
        title: Text(item.deckTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${formatDateTime(s.completedAt!)} · ${cardsCount(s.totalAnswers)}',
        ),
        trailing: Text(
          '${s.knownPercentage.toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
