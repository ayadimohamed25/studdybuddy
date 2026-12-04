import 'package:flutter/material.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/subject.dart';
import 'subject_form_sheet.dart';

/// Shows the rename sheet; resolves to the new name, or `null` if cancelled.
Future<String?> askNewSubjectName(BuildContext context, Subject subject) async {
  final result = await SubjectFormSheet.show(context, initial: subject);
  return result?.name;
}

/// Asks "Delete `name` and its N notes?" (AC5).
Future<bool> confirmSubjectDelete(
  BuildContext context, {
  required String name,
  required int noteCount,
}) {
  final notes = noteCount == 1 ? '1 note' : '$noteCount notes';
  return showConfirmDialog(
    context,
    title: 'Delete $name and its $notes?',
    message: "This can't be undone.",
    confirmLabel: 'Delete',
    destructive: true,
  );
}
