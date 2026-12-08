import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/plural.dart';
import '../../domain/entities/deck_summary.dart';

enum _DeckAction { edit, delete }

class DeckCard extends StatelessWidget {
  const DeckCard({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final DeckSummary summary;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deck = summary.deck;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      deck.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<_DeckAction>(
                    onSelected: (action) => switch (action) {
                      _DeckAction.edit => onEdit(),
                      _DeckAction.delete => onDelete(),
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: _DeckAction.edit, child: Text(AppStrings.edit)),
                      PopupMenuItem(value: _DeckAction.delete, child: Text(AppStrings.delete)),
                    ],
                  ),
                ],
              ),
              if (deck.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 8),
                  child: Text(
                    deck.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: summary.masteryPercentage / 100,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${cardsCount(summary.totalCards)} · '
                '${AppStrings.mastered} ${summary.masteredCards}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
