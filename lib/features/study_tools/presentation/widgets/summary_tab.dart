import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/validation/study_rules.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'ai_error_card.dart';
import 'ai_intro_card.dart';
import 'ai_loading_card.dart';
import 'study_tab_body.dart';

/// Summary tool (AC3–AC5).
class SummaryTab extends StatelessWidget {
  const SummaryTab({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SummaryCubit>();
    final canUseAi = StudyRules.canUseAi(note);
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) => switch (state.status) {
        SummaryStatus.initial => AiIntroCard(
          icon: Icons.auto_awesome,
          title: 'Summarize this note',
          message:
              'Get ${AiConfig.minSummaryBullets}–${AiConfig.maxSummaryBullets} '
              "key points from your note, in the note's language. "
              'The summary is saved on the note.',
          actionLabel: 'Generate summary',
          canUseAi: canUseAi,
          onGenerate: () => cubit.generate(note),
        ),
        SummaryStatus.loading => const AiLoadingCard(
          label: 'Generating summary…',
        ),
        // A failed Regenerate keeps the previous summary on screen.
        SummaryStatus.failure when !state.hasSummary => AiErrorCard(
          message: state.errorMessage ?? '',
          onRetry: () => cubit.generate(note),
        ),
        SummaryStatus.success || SummaryStatus.failure => _SummaryResult(
          state: state,
          canUseAi: canUseAi,
          onRegenerate: () => cubit.generate(note),
        ),
      },
    );
  }
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({
    required this.state,
    required this.canUseAi,
    required this.onRegenerate,
  });

  final SummaryState state;
  final bool canUseAi;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final generatedAt = state.generatedAt;
    final errorMessage = state.errorMessage;
    return StudyTabBody(
      children: [
        if (state.status == SummaryStatus.failure && errorMessage != null) ...[
          _RegenerateErrorBanner(message: errorMessage, onRetry: onRegenerate),
          const SizedBox(height: 16),
        ],
        if (state.isStale) ...[
          const _StaleBanner(),
          const SizedBox(height: 16),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Summary', style: theme.textTheme.titleLarge),
                if (generatedAt != null) ...[
                  const SizedBox(height: 4),
                  _GeneratedDate(generatedAt),
                ],
                const SizedBox(height: 16),
                for (final bullet in state.bullets) _Bullet(bullet),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: canUseAi ? onRegenerate : null,
          icon: const Icon(Icons.refresh),
          label: const Text('Regenerate'),
        ),
        if (!canUseAi) ...[
          const SizedBox(height: 8),
          Text(
            StudyRules.tooShortMessage,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _GeneratedDate extends StatelessWidget {
  const _GeneratedDate(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = MaterialLocalizations.of(context).formatMediumDate(date);
    return Row(
      children: [
        Icon(Icons.schedule, size: 16, color: theme.colorScheme.secondary),
        const SizedBox(width: 6),
        Text(
          'Generated $formatted',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}

/// Regenerate failed: the error and *Retry*, above the kept summary (AC11).
class _RegenerateErrorBanner extends StatelessWidget {
  const _RegenerateErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onError = theme.colorScheme.onErrorContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 20, color: onError),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: onError),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

/// "Your note changed since this summary" (AC5).
class _StaleBanner extends StatelessWidget {
  const _StaleBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your note changed since this summary',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: CircleAvatar(
              radius: 3,
              backgroundColor: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
