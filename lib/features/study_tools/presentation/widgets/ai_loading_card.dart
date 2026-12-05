import 'package:flutter/material.dart';

import 'study_tab_body.dart';

/// Loading state of a tab: a spinner, what is being generated and
/// placeholder lines.
class AiLoadingCard extends StatelessWidget {
  const AiLoadingCard({required this.label, super.key});

  final String label;

  static const List<double> _lineWidths = [1, 0.92, 0.85, 0.95, 0.75];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StudyTabBody(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(label, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ExcludeSemantics(
                  child: Column(
                    children: [
                      for (final width in _lineWidths)
                        _PlaceholderLine(
                          widthFactor: width,
                          color: theme.colorScheme.surfaceContainer,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlaceholderLine extends StatelessWidget {
  const _PlaceholderLine({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(radius: 4, backgroundColor: color),
          const SizedBox(width: 12),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: widthFactor,
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
