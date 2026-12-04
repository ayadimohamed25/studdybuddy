import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/presentation/widgets/subject_dialogs.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import 'note_tile.dart';

enum _SubjectMenu { rename, delete }

class NotesView extends StatelessWidget {
  const NotesView({required this.subjectId, super.key});

  final String subjectId;

  void _newNote(BuildContext context) =>
      context.push(AppRoutes.newNote(subjectId));

  Future<void> _rename(BuildContext context, Subject subject) async {
    final cubit = context.read<NotesCubit>();
    final name = await askNewSubjectName(context, subject);
    if (name == null) return;
    await cubit.renameSubject(name);
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<NotesCubit>();
    final count = await cubit.countNotes();
    if (count == null || !context.mounted) return;
    final confirmed = await confirmSubjectDelete(
      context,
      name: subject.name,
      noteCount: count,
    );
    if (!confirmed) return;
    final deleted = await cubit.deleteSubject();
    if (deleted && context.mounted) context.go(AppRoutes.subjects);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesCubit, NotesState>(
      listenWhen: (previous, current) =>
          current.actionError != null &&
          previous.actionError != current.actionError,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.actionError!))),
      builder: (context, state) {
        final subject = state.subject;
        final showFab = state.status == NotesStatus.success;
        return Scaffold(
          appBar: AppBar(
            title: Text(subject?.name ?? ''),
            actions: [
              if (subject != null)
                PopupMenuButton<_SubjectMenu>(
                  tooltip: 'Subject options',
                  onSelected: (action) => switch (action) {
                    _SubjectMenu.rename => _rename(context, subject),
                    _SubjectMenu.delete => _delete(context, subject),
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: _SubjectMenu.rename,
                      child: Text('Rename subject'),
                    ),
                    PopupMenuItem(
                      value: _SubjectMenu.delete,
                      child: Text(
                        'Delete subject',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: () => _newNote(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New note'),
                )
              : null,
          body: switch (state.status) {
            NotesStatus.initial || NotesStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            NotesStatus.failure => ErrorRetryView(
              message: state.errorMessage ?? '',
              onRetry: () => context.read<NotesCubit>().load(subjectId),
            ),
            NotesStatus.success when state.notes.isEmpty => EmptyStateView(
              icon: Icons.note_add_outlined,
              title: 'No notes yet',
              message: 'Write your first note for this subject.',
              actionLabel: 'New note',
              onAction: () => _newNote(context),
            ),
            NotesStatus.success => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: state.notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return NoteTile(
                  note: note,
                  onTap: () => context.push(AppRoutes.note(subjectId, note.id)),
                );
              },
            ),
          },
        );
      },
    );
  }
}
