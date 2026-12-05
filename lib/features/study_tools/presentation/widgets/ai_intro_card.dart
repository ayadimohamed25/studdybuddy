import 'package:flutter/material.dart';

import '../../domain/validation/study_rules.dart';
import 'study_tab_body.dart';

/// Idle state of a tab: what the tool does and its *Generate* button.
/// When the note is too short the button is disabled with a hint (AC2).
class AiIntroCard extends StatelessWidget {
  const AiIntroCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.canUseAi,
    required this.onGenerate,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final bool canUseAi;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return StudyTabBody(
      center: canUseAi,
      children: [canUseAi ? _ready(context) : _tooShort(context)],
    );
  }

  Widget _ready(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primaryFixed.withValues(
                alpha: 0.4,
              ),
              foregroundColor: theme.colorScheme.primary,
              child: Icon(icon),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome),
                label: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tooShort(BuildContext context) {
    final theme = Theme.of(context);
    final hintStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.secondary,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(StudyRules.tooShortMessage, style: hintStyle),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: null, child: Text(actionLabel)),
            ),
          ],
        ),
      ),
    );
  }
}
