import 'package:flutter/material.dart';

/// How an option looks once the question is answered.
enum QuizOptionStatus {
  /// Not answered yet.
  idle,

  /// The right answer (picked or not).
  correct,

  /// Picked, but wrong.
  wrong,

  /// Answered, and this option is neither picked nor right.
  dimmed;

  static QuizOptionStatus of({
    required int option,
    required int? answer,
    required int correctIndex,
  }) {
    if (answer == null) return idle;
    if (option == correctIndex) return correct;
    if (option == answer) return wrong;
    return dimmed;
  }
}

/// A lettered answer button (A–D) with right/wrong feedback.
class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    required this.index,
    required this.text,
    required this.status,
    required this.onTap,
    super.key,
  });

  final int index;
  final String text;
  final QuizOptionStatus status;

  /// `null` once the question is answered.
  final VoidCallback? onTap;

  String get _letter => String.fromCharCode(65 + index);

  bool get _highlighted =>
      status == QuizOptionStatus.correct || status == QuizOptionStatus.wrong;

  String? get _note => switch (status) {
    QuizOptionStatus.correct => 'Correct answer',
    QuizOptionStatus.wrong => 'Your answer',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, border, accent) = switch (status) {
      QuizOptionStatus.idle => (
        scheme.surfaceContainerLowest,
        scheme.outlineVariant.withValues(alpha: 0.5),
        scheme.onSurface,
      ),
      QuizOptionStatus.correct => (
        scheme.tertiary.withValues(alpha: 0.12),
        scheme.tertiary,
        scheme.tertiary,
      ),
      QuizOptionStatus.wrong => (
        scheme.errorContainer,
        scheme.error,
        scheme.error,
      ),
      QuizOptionStatus.dimmed => (
        scheme.surfaceContainerLowest,
        scheme.outlineVariant.withValues(alpha: 0.5),
        scheme.outline,
      ),
    };
    final note = _note;

    return Semantics(
      button: onTap != null,
      label: note == null
          ? 'Option $_letter: $text'
          : 'Option $_letter: $text, $note',
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: _highlighted ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _LetterBadge(
                    letter: _letter,
                    highlighted: _highlighted,
                    accent: accent,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _Label(text: text, note: note, accent: accent),
                  ),
                  if (_highlighted)
                    Icon(
                      status == QuizOptionStatus.correct
                          ? Icons.check
                          : Icons.close,
                      color: accent,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({
    required this.letter,
    required this.highlighted,
    required this.accent,
  });

  final String letter;
  final bool highlighted;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 18,
      backgroundColor: highlighted
          ? accent
          : theme.colorScheme.surfaceContainer,
      foregroundColor: highlighted
          ? theme.colorScheme.onPrimary
          : theme.colorScheme.onSurfaceVariant,
      child: Text(letter, style: theme.textTheme.labelLarge),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.note, required this.accent});

  final String text;
  final String? note;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: accent)),
        if (note != null)
          Text(
            note,
            style: theme.textTheme.labelMedium?.copyWith(color: accent),
          ),
      ],
    );
  }
}
