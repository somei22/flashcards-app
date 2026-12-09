import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/math_utils.dart';
import '../../../../core/utils/plural.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../decks/domain/entities/deck.dart';
import '../../../decks/presentation/cubit/decks_cubit.dart';
import '../../domain/entities/flashcard.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import '../widgets/flashcard_tile.dart';

/// Экран выбранной колоды: описание, прогресс, список карточек, запуск обучения.
class DeckPage extends StatefulWidget {
  const DeckPage({super.key, required this.deckId});

  final String deckId;

  @override
  State<DeckPage> createState() => _DeckPageState();
}

class _DeckPageState extends State<DeckPage> {
  @override
  void initState() {
    super.initState();
    context.read<FlashcardsCubit>().load(widget.deckId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) => switch (state) {
        FlashcardsInitial() || FlashcardsLoading() => Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          ),
        FlashcardsError(:final message, :final notFound) => Scaffold(
            appBar: AppBar(),
            body: ErrorView(
              message: message,
              actionLabel: notFound ? AppStrings.toHome : AppStrings.retry,
              onAction: notFound
                  ? () => context.go('/')
                  : () => context.read<FlashcardsCubit>().load(widget.deckId),
            ),
          ),
        FlashcardsEmpty(:final deck) => _content(context, deck, const []),
        FlashcardsLoaded(:final deck, :final cards) => _content(context, deck, cards),
      },
    );
  }

  Widget _content(BuildContext context, Deck deck, List<Flashcard> cards) {
    final cubit = context.read<FlashcardsCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: AppStrings.edit,
            onPressed: () =>
                context.push('/decks/${deck.id}/edit').then((_) => cubit.load(deck.id)),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: AppStrings.delete,
            onPressed: () => _deleteDeck(context, deck),
          ),
        ],
      ),
      body: cards.isEmpty
          ? MessageView(
              icon: Icons.note_add_outlined,
              title: AppStrings.noCardsTitle,
              message: AppStrings.noCardsMessage,
              actionLabel: AppStrings.addCard,
              onAction: () => context.push('/decks/${deck.id}/cards/create'),
            )
          : _CardsList(deck: deck, cards: cards, onDelete: (c) => _deleteCard(context, c)),
      floatingActionButton: cards.isEmpty
    ? null
    : Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FloatingActionButton.extended(
            onPressed: () =>
                context.push('/decks/${deck.id}/cards/create'),
            icon: const Icon(Icons.add),
            label: const Text('Создать карточку'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            // Пустую колоду учить нельзя — кнопка недоступна.
            onPressed: cards.isEmpty
                ? null
                : () => context.push('/decks/${deck.id}/study'),
            icon: const Icon(Icons.play_arrow),
            label: const Text(AppStrings.startStudy),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteDeck(BuildContext context, Deck deck) async {
    final decks = context.read<DecksCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteDeckTitle,
      message: AppStrings.deleteDeckMessage(deck.title),
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (!confirmed) return;
    final error = await decks.delete(deck.id);
    if (!context.mounted) return;
    if (error != null) {
      showMessage(context, error);
    } else {
      context.pop();
    }
  }

  Future<void> _deleteCard(BuildContext context, Flashcard card) async {
    final cubit = context.read<FlashcardsCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteCardTitle,
      message: AppStrings.deleteCardMessage,
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (!confirmed) return;
    final error = await cubit.delete(deckId: card.deckId, cardId: card.id);
    if (error != null && context.mounted) showMessage(context, error);
  }
}

class _CardsList extends StatelessWidget {
  const _CardsList({required this.deck, required this.cards, required this.onDelete});

  final Deck deck;
  final List<Flashcard> cards;
  final ValueChanged<Flashcard> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mastered = cards.where((c) => c.isMastered).length;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: cards.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (deck.description.isNotEmpty) ...[
                  Text(deck.description, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                ],
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: percentage(mastered, cards.length) / 100,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${cardsCount(cards.length)} · ${AppStrings.mastered} $mastered',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          );
        }
        final card = cards[index - 1];
        return FlashcardTile(
          card: card,
          onTap: () => context.push('/decks/${deck.id}/cards/${card.id}/edit'),
          onDelete: () => onDelete(card),
        );
      },
    );
  }
}
