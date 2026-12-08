import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../cubit/study_cubit.dart';
import '../cubit/study_state.dart';
import '../widgets/study_card_view.dart';

class StudyPage extends StatefulWidget {
  const StudyPage({super.key, required this.deckId});

  final String deckId;

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  @override
  void initState() {
    super.initState();
    context.read<StudyCubit>().start(widget.deckId);
  }

  Future<void> _requestExit() async {
    final cubit = context.read<StudyCubit>();
    final current = cubit.state;
    if (current is StudyInProgress && current.session.totalAnswers > 0) {
      final confirmed = await showConfirmDialog(
        context,
        title: AppStrings.exitStudyTitle,
        message: AppStrings.exitStudyMessage,
        confirmLabel: AppStrings.leave,
        cancelLabel: AppStrings.stay,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    cubit.exit(); // экран перестраивается без PopScope, затем закрываем
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudyCubit, StudyState>(
      listenWhen: (_, current) => current is StudyCompleted,
      listener: (context, state) {
        if (state is StudyCompleted) {
          context.pushReplacement('/study/${state.session.id}/results');
        }
      },
      builder: (context, state) => switch (state) {
        StudyInitial() || StudyCompleted() => Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          ),
        StudyError(:final message, :final isEmptyDeck) => Scaffold(
            appBar: AppBar(),
            body: isEmptyDeck
                ? MessageView(
                    icon: Icons.note_add_outlined,
                    title: message,
                    message: AppStrings.noCardsMessage,
                    actionLabel: AppStrings.addCard,
                    onAction: () =>
                        context.pushReplacement('/decks/${widget.deckId}/cards/create'),
                  )
                : ErrorView(message: message),
          ),
        StudyInProgress() => _buildInProgress(context, state),
      },
    );
  }

  Widget _buildInProgress(BuildContext context, StudyInProgress state) {
    final total = state.cards.length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: AppStrings.exit,
            onPressed: _requestExit,
          ),
          title: Text(AppStrings.positionOf(state.currentIndex + 1, total)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: state.progress, minHeight: 4),
          ),
        ),
        body: SafeArea(
          child: StudyCardView(
            key: ValueKey(state.currentCard.id),
            card: state.currentCard,
            enabled: !state.isSubmitting,
            onAnswer: (known) => context.read<StudyCubit>().answer(known: known),
          ),
        ),
      ),
    );
  }
}
