import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validation/study_rules.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'ai_error_card.dart';
import 'ai_intro_card.dart';
import 'ai_loading_card.dart';
import 'quiz_question_view.dart';
import 'quiz_score_view.dart';

/// Quiz tool (AC6–AC8).
class QuizTab extends StatelessWidget {
  const QuizTab({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) => switch (state.status) {
        QuizStatus.initial => AiIntroCard(
          icon: Icons.quiz_outlined,
          title: 'Test yourself',
          message:
              'Answer ${AiConfig.quizSize} multiple-choice questions about '
              'this note, '
              'one at a time.',
          actionLabel: 'Generate quiz',
          canUseAi: StudyRules.canUseAi(note),
          onGenerate: () => cubit.generate(note),
        ),
        QuizStatus.loading => const AiLoadingCard(label: 'Generating quiz…'),
        QuizStatus.failure => AiErrorCard(
          message: state.errorMessage ?? '',
          onRetry: () => cubit.generate(note),
        ),
        QuizStatus.inProgress => QuizQuestionView(state: state),
        QuizStatus.finished => QuizScoreView(
          state: state,
          onNewQuiz: () => cubit.generate(note),
        ),
      },
    );
  }
}
