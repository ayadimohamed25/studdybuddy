import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'quiz_option_tile.dart';
import 'study_tab_body.dart';

/// One question: progress, the 4 options and, once answered, the feedback.
class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({required this.state, super.key});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<QuizCubit>();
    final question = state.currentQuestion;
    final answer = state.currentAnswer;
    final total = state.questions.length;
    return StudyTabBody(
      children: [
        Text(
          '${state.currentIndex + 1} / $total',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (state.currentIndex + 1) / total,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              question.question,
              style: theme.textTheme.headlineSmall,
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: QuizOptionTile(
              index: i,
              text: question.options[i],
              status: QuizOptionStatus.of(
                option: i,
                answer: answer,
                correctIndex: question.correctIndex,
              ),
              onTap: answer == null ? () => cubit.answer(i) : null,
            ),
          ),
        if (answer != null) ...[
          const SizedBox(height: 4),
          QuizFeedback(
            isCorrect: question.isCorrect(answer),
            explanation: question.explanation,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: cubit.next,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward),
            label: Text(state.isLastQuestion ? 'See score' : 'Next question'),
          ),
        ],
      ],
    );
  }
}

/// Right/wrong with a one-sentence explanation (AC7). Color is always
/// paired with an icon and a label.
class QuizFeedback extends StatelessWidget {
  const QuizFeedback({
    required this.isCorrect,
    required this.explanation,
    super.key,
  });

  final bool isCorrect;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isCorrect
        ? theme.colorScheme.tertiary
        : theme.colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_outline : Icons.error_outline,
                  color: color,
                ),
                const SizedBox(width: 10),
                Text(
                  isCorrect ? 'Correct!' : 'Not quite',
                  style: theme.textTheme.titleMedium?.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(explanation, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
