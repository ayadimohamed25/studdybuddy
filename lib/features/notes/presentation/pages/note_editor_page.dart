import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/note_editor_cubit.dart';
import '../widgets/note_editor_view.dart';

/// Creates a note when [noteId] is `null`, otherwise edits it.
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({required this.subjectId, super.key, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..start(subjectId: subjectId, noteId: noteId),
      child: NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}
