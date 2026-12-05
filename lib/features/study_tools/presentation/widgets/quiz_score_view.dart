import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'study_tab_body.dart';

/// Final score x/5 with each question's result and explanation,
/// *Retry same quiz* and *New quiz* (AC8).
class QuizScoreView extends StatelessWidget {
  const QuizScoreView({
    required this.state,
    required this.onNewQuiz,
    super.key,
  });

  final QuizState state;
  final VoidCallback onNewQuiz;

  String get _message {
    final ratio = state.score / state.questions.length;
    if (ratio == 1) return 'Perfect score! You know this note well.';
    if (ratio >= 0.6) {
      return 'Good effort! Review the explanations and try again.';
    }
    return 'Keep going! Re-read your note and try again.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = state.questions.length;
    return StudyTabBody(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _ScoreRing(score: state.score, total: total),
                const SizedBox(height: 16),
                Text('Quiz complete', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  _message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < total; i++) ...[
                  const Divider(height: 1),
                  _ResultRow(state: state, index: i),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: context.read<QuizCubit>().retry,
          icon: const Icon(Icons.replay),
          label: const Text('Retry same quiz'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onNewQuiz,
          icon: const Icon(Icons.auto_awesome),
          label: const Text('New quiz'),
        ),
      ],
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score, required this.total});

  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Score: $score out of $total',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 120,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: score / total,
              strokeWidth: 10,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
            Center(
              child: Text(
                '$score/$total',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.state, required this.index});

  final QuizState state;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = state.questions[index];
    final correct = state.isAnswerCorrect(index);
    return Semantics(
      label:
          '${correct ? 'Correct' : 'Wrong'}: ${question.question} '
          '${question.explanation}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              correct ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: correct
                  ? theme.colorScheme.tertiary
                  : theme.colorScheme.error,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(question.question, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(
                    question.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
