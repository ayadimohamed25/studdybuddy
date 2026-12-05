import 'package:flutter/material.dart';

/// Scrollable tab content: 20 px margins, capped at 480 px wide (DESIGN.md).
class StudyTabBody extends StatelessWidget {
  const StudyTabBody({required this.children, super.key, this.center = false});

  final List<Widget> children;

  /// Vertically centers short content (idle and error cards).
  final bool center;

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 20, 20, 32);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: _padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: center
                ? (constraints.maxHeight - _padding.vertical).clamp(
                    0,
                    double.infinity,
                  )
                : 0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
