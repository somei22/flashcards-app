import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../flashcards/domain/entities/flashcard.dart';

/// Одна карточка с переворотом и кнопками ответа.
/// Создавайте с key: ValueKey(card.id), чтобы состояние сбрасывалось на новой карточке.
class StudyCardView extends StatefulWidget {
  const StudyCardView({
    super.key,
    required this.card,
    required this.onAnswer,
    this.enabled = true,
  });

  final Flashcard card;
  final ValueChanged<bool> onAnswer;
  final bool enabled;

  @override
  State<StudyCardView> createState() => _StudyCardViewState();
}

class _StudyCardViewState extends State<StudyCardView> {
  bool _showingBack = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAnswer = _showingBack && widget.enabled;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: constraints.maxHeight,
                width: constraints.maxWidth,
                child: FlipCard(
                  direction: FlipDirection.HORIZONTAL,
                  onFlipDone: (isFront) => setState(() => _showingBack = !isFront),
                  front: _Side(label: AppStrings.question, text: widget.card.front),
                  back: _Side(label: AppStrings.answer, text: widget.card.back),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _showingBack ? AppStrings.chooseAnswer : AppStrings.tapToFlip,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canAnswer ? () => widget.onAnswer(false) : null,
                  icon: const Icon(Icons.close),
                  label: const Text(AppStrings.dontKnow),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: canAnswer ? () => widget.onAnswer(true) : null,
                  icon: const Icon(Icons.check),
                  label: const Text(AppStrings.know),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox.expand(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
