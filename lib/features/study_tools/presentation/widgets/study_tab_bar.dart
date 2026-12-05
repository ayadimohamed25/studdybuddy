import 'package:flutter/material.dart';

/// Segmented control for the three study tools (AC1).
class StudyTabBar extends StatelessWidget {
  const StudyTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14111D2E),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: theme.textTheme.labelLarge,
        unselectedLabelStyle: theme.textTheme.labelLarge,
        splashBorderRadius: BorderRadius.circular(10),
        tabs: const [
          Tab(text: 'Summary'),
          Tab(text: 'Quiz'),
          Tab(text: 'Flashcards'),
        ],
      ),
    );
  }
}
