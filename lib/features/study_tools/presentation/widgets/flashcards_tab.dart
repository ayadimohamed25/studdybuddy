import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validation/study_rules.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'ai_error_card.dart';
import 'ai_intro_card.dart';
import 'ai_loading_card.dart';
import 'flip_card.dart';
import 'study_tab_body.dart';

/// Flashcards tool (AC9, AC10).
class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FlashcardsCubit>();
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) => switch (state.status) {
        FlashcardsStatus.initial => AiIntroCard(
          icon: Icons.style_outlined,
          title: 'Memorize with flashcards',
          message:
              'Get ${AiConfig.flashcardCount} cards with the key ideas of '
              'your note. Tap to flip.',
          actionLabel: 'Generate flashcards',
          canUseAi: StudyRules.canUseAi(note),
          onGenerate: () => cubit.generate(note),
        ),
        FlashcardsStatus.loading => const AiLoadingCard(
          label: 'Generating flashcards…',
        ),
        FlashcardsStatus.failure => AiErrorCard(
          message: state.errorMessage ?? '',
          onRetry: () => cubit.generate(note),
        ),
        FlashcardsStatus.success => _Deck(state: state),
      },
    );
  }
}

class _Deck extends StatelessWidget {
  const _Deck({required this.state});

  final FlashcardsState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<FlashcardsCubit>();
    final total = state.cards.length;
    return StudyTabBody(
      children: [
        Text(
          '${state.index + 1} / $total',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (state.index + 1) / total,
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FlipCard(
          key: ValueKey(state.index),
          card: state.currentCard,
          isFlipped: state.isFlipped,
          onFlip: cubit.flip,
          onSwipeNext: cubit.next,
          onSwipePrevious: cubit.previous,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _NavButton(
              icon: Icons.arrow_back,
              label: 'Previous',
              filled: false,
              onPressed: state.hasPrevious ? cubit.previous : null,
            ),
            const SizedBox(width: 32),
            _NavButton(
              icon: Icons.arrow_forward,
              label: 'Next',
              filled: true,
              onPressed: state.hasNext ? cubit.next : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(minimumSize: const Size.square(56));
    final button = filled
        ? IconButton.filled(
            onPressed: onPressed,
            tooltip: label,
            style: style,
            icon: Icon(icon),
          )
        : IconButton.filledTonal(
            onPressed: onPressed,
            tooltip: label,
            style: style,
            icon: Icon(icon),
          );
    return Column(
      children: [
        button,
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
      ],
    );
  }
}
