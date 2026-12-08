import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/flashcard.dart';

class FlashcardTile extends StatelessWidget {
  const FlashcardTile({
    super.key,
    required this.card,
    required this.onTap,
    required this.onDelete,
  });

  final Flashcard card;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          card.isMastered ? Icons.check_circle : Icons.radio_button_unchecked,
          color: card.isMastered ? scheme.primary : scheme.outline,
        ),
        title: Text(card.front, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(card.back, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: AppStrings.delete,
          onPressed: onDelete,
        ),
      ),
    );
  }
}
