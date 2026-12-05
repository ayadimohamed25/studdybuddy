import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subject.dart';

enum _SubjectAction { rename, delete }

/// A subject in the list: a card with a stripe in the subject's color, its
/// name and a Rename / Delete menu.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
    super.key,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(subject.colorValue);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: color, child: const SizedBox(width: 6)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: AppTheme.controlRadius,
                        ),
                        child: Icon(
                          Icons.menu_book_outlined,
                          size: 22,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          subject.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      PopupMenuButton<_SubjectAction>(
                        tooltip: 'Options for ${subject.name}',
                        icon: Icon(
                          Icons.more_vert,
                          color: theme.colorScheme.secondary,
                        ),
                        onSelected: (action) => switch (action) {
                          _SubjectAction.rename => onRename(),
                          _SubjectAction.delete => onDelete(),
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: _SubjectAction.rename,
                            child: Text('Rename'),
                          ),
                          PopupMenuItem(
                            value: _SubjectAction.delete,
                            child: Text(
                              'Delete',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
