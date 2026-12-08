import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/study_session.dart';
import '../cubit/study_cubit.dart';
import '../cubit/study_state.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  @override
  void initState() {
    super.initState();
    context.read<StudyCubit>().loadResults(widget.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.resultsTitle), automaticallyImplyLeading: false),
      body: BlocBuilder<StudyCubit, StudyState>(
        builder: (context, state) {
          // Показываем только результаты именно этой сессии.
          if (state is StudyCompleted && state.session.id == widget.sessionId) {
            return _Results(session: state.session);
          }
          if (state is StudyError) return ErrorView(message: state.message);
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Text(
                  '${session.knownPercentage.toStringAsFixed(0)}%',
                  style: theme.textTheme.displayMedium
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                Text(AppStrings.knownPercent, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                _Row(AppStrings.cardsPassed, '${session.totalAnswers}'),
                _Row(AppStrings.knownAnswers, '${session.knownAnswers}'),
                _Row(AppStrings.unknownAnswers, '${session.unknownAnswers}'),
                _Row(AppStrings.masteredInDeck, '${session.masteredCards}'),
                if (session.completedAt != null)
                  _Row(AppStrings.completedAt, formatDateTime(session.completedAt!)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.pushReplacement('/decks/${session.deckId}/study'),
            icon: const Icon(Icons.replay),
            label: const Text(AppStrings.repeatStudy),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.pop(),
            child: const Text(AppStrings.backToDeck),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text(AppStrings.toHome),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      );
}
