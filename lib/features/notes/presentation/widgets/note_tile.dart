import 'package:flutter/material.dart';

import '../../domain/entities/note.dart';

/// A note in the list: title, first 2 lines of content, last-edited date.
class NoteTile extends StatelessWidget {
  const NoteTile({required this.note, required this.onTap, super.key});

  final Note note;
  final VoidCallback onTap;

  String _edited(BuildContext context) {
    final updatedAt = note.updatedAt;
    if (updatedAt == null) return 'Edited just now';
    final date = MaterialLocalizations.of(context).formatMediumDate(updatedAt);
    return 'Edited $date';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              if (note.content.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  note.content.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 15,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _edited(context),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.secondary,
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
