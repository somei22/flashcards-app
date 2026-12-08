import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/deck_summary.dart';
import '../cubit/decks_cubit.dart';
import '../cubit/decks_state.dart';
import '../widgets/deck_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myDecks),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: AppStrings.statistics,
            onPressed: () => context.push('/statistics'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: AppStrings.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<DecksCubit, DecksState>(
        builder: (context, state) => switch (state) {
          DecksInitial() || DecksLoading() =>
            const Center(child: CircularProgressIndicator()),
          DecksEmpty() => MessageView(
              icon: Icons.style_outlined,
              title: AppStrings.emptyDecksTitle,
              message: AppStrings.emptyDecksMessage,
              actionLabel: AppStrings.createFirstDeck,
              onAction: () => context.push('/decks/create'),
            ),
          DecksError(:final message) => ErrorView(
              message: message,
              actionLabel: AppStrings.retry,
              onAction: () => context.read<DecksCubit>().load(),
            ),
          DecksLoaded(:final decks) => _DeckList(decks: decks),
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/decks/create'),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.newDeck),
      ),
    );
  }
}

class _DeckList extends StatelessWidget {
  const _DeckList({required this.decks});

  final List<DeckSummary> decks;

  Future<void> _delete(BuildContext context, DeckSummary summary) async {
    final cubit = context.read<DecksCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteDeckTitle,
      message: AppStrings.deleteDeckMessage(summary.deck.title),
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (!confirmed) return;
    final error = await cubit.delete(summary.deck.id);
    if (error != null && context.mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DecksCubit>();
    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: decks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final summary = decks[index];
          final id = summary.deck.id;
          return DeckCard(
            summary: summary,
            // После возврата с экрана колоды счётчики могли измениться.
            onTap: () => context.push('/decks/$id').then((_) => cubit.load()),
            onEdit: () => context.push('/decks/$id/edit'),
            onDelete: () => _delete(context, summary),
          );
        },
      ),
    );
  }
}
