import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Shared frame for the auth screens: scrollable, content capped at 480 px
/// wide. A brand mark, a centered title and subtitle, then [body] in a
/// white card, then [footer] (links) under the card.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.subtitle,
    required this.body,
    super.key,
    this.footer = const [],
    this.showBackButton = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> body;
  final List<Widget> footer;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Scaffold(
      appBar: showBackButton ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: _BrandMark()),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: AppTheme.cardRadius,
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: body,
                      ),
                    ),
                  ),
                  if (footer.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ...footer,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// StudyBuddy mark: a white disc with a soft shadow around a teal tile.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          shape: BoxShape.circle,
          boxShadow: AppTheme.softShadow,
        ),
        alignment: Alignment.center,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: AppTheme.controlRadius,
          ),
          child: Icon(
            Icons.school_outlined,
            size: 30,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
