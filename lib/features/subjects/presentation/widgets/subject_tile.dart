import 'package:flutter/material.dart';

import '../../domain/entities/subject.dart';

enum _SubjectAction { rename, delete }

/// A subject in the list: its color, its name and a Rename / Delete menu.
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
    return Card(
      child: ListTile(
        onTap: onTap,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        minVerticalPadding: 12,
        leading: CircleAvatar(
          backgroundColor: Color(subject.colorValue),
          foregroundColor: Colors.white,
          child: const Icon(Icons.menu_book_outlined, size: 20),
        ),
        title: Text(
          subject.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        trailing: PopupMenuButton<_SubjectAction>(
          tooltip: 'Options for ${subject.name}',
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
      ),
    );
  }
}
