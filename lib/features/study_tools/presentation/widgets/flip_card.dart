import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/flashcard.dart';

/// A flashcard that flips on tap and moves on horizontal swipe (AC10).
///
/// Give each card its own key so a new card never animates from the
/// previous card's back side (which would reveal the answer).
class FlipCard extends StatelessWidget {
  const FlipCard({
    required this.card,
    required this.isFlipped,
    required this.onFlip,
    required this.onSwipeNext,
    required this.onSwipePrevious,
    super.key,
  });

  final Flashcard card;
  final bool isFlipped;
  final VoidCallback onFlip;
  final VoidCallback onSwipeNext;
  final VoidCallback onSwipePrevious;

  static const double _swipeVelocity = 250;

  void _onSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -_swipeVelocity) onSwipeNext();
    if (velocity > _swipeVelocity) onSwipePrevious();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: isFlipped ? 'Answer: ${card.back}' : 'Question: ${card.front}',
      hint: isFlipped ? 'Tap to see the question' : 'Tap to see the answer',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onFlip,
        onHorizontalDragEnd: _onSwipe,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: isFlipped ? math.pi : 0),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          builder: (context, angle, _) {
            final showBack = angle > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: _Face(label: 'ANSWER', text: card.back),
                    )
                  : _Face(label: 'QUESTION', text: card.front, showHint: true),
            );
          },
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.label, required this.text, this.showHint = false});

  final String label;
  final String text;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.secondary;
    return Card(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 320),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                text,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (showHint)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app_outlined, size: 18, color: secondary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Tap to flip · Swipe for next',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: secondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
