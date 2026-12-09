
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
        title: Text(
  'Мои колоды',
  style: GoogleFonts.paytoneOne(
    fontSize: 24,
    color: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFEAF4ED)
        : const Color(0xFF263C30),
  ),
),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 21,
                  color: Color(0xFF244D3C),
                ),
                onPressed: () => context.push('/settings'),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DecksCubit, DecksState>(
        builder: (context, state) {
          if (state is DecksInitial || state is DecksLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DecksError) {
            return ErrorView(
              message: state.message,
              actionLabel: AppStrings.retry,
              onAction: () => context.read<DecksCubit>().load(),
            );
          }

          if (state is DecksEmpty) {
            return MessageView(
              icon: Icons.auto_stories_rounded,
              title: AppStrings.emptyDecksTitle,
              message: AppStrings.emptyDecksMessage,
              actionLabel: AppStrings.createFirstDeck,
              onAction: () => context.push('/decks/create'),
            );
          }

          if (state is DecksLoaded) {
            return _HomeContent(decks: state.decks);
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: const _HomeBottomBar(),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  const _HomeBottomBar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: 84,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 70,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        icon: Icons.auto_stories_rounded,
                        label: 'Колоды',
                        selected: true,
                        onTap: () {},
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.bar_chart_rounded,
                        label: 'Статистика',
                        selected: false,
                        onTap: () => context.push('/statistics'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: FloatingActionButton(
                    heroTag: 'createDeckButton',
                    onPressed: () => context.push('/decks/create'),
                    child: const Icon(Icons.add_rounded, size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: selected ? colors.primary : colors.onSurfaceVariant,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.decks});

  final List<DeckSummary> decks;

  Future<void> _delete(
    BuildContext context,
    DeckSummary summary,
  ) async {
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

    if (error != null && context.mounted) {
      showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DecksCubit>();

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.95,
        ),
        itemCount: decks.length,
        itemBuilder: (context, index) {
          final summary = decks[index];
          final id = summary.deck.id;

          return DeckCard(
            summary: summary,
            onTap: () => context
                .push('/decks/$id')
                .then((_) => cubit.load()),
            onEdit: () => context.push('/decks/$id/edit'),
            onDelete: () => _delete(context, summary),
          );
        },
      ),
    );
  }
}
