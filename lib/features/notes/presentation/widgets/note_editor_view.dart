import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../domain/validation/note_rules.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';

const String _saveToStudyHint = 'Save your changes to use Study';

class NoteEditorView extends StatefulWidget {
  const NoteEditorView({required this.subjectId, super.key, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  final _title = TextEditingController();
  final _content = TextEditingController();

  /// Fields are filled once, on load, so later states never overwrite typing.
  /// A new note has nothing to load.
  late bool _fieldsFilled = widget.noteId == null;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _backToList() => context.go(AppRoutes.subject(widget.subjectId));

  void _showSnackBar(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _listener(BuildContext context, NoteEditorState state) {
    if (!_fieldsFilled && state.status == NoteEditorStatus.ready) {
      _fieldsFilled = true;
      _title.text = state.title;
      _content.text = state.content;
    }
    switch (state.status) {
      case NoteEditorStatus.saved || NoteEditorStatus.deleted:
        _backToList();
      case NoteEditorStatus.notFound:
        _showSnackBar(state.errorMessage ?? 'This note was deleted');
        _backToList();
      case NoteEditorStatus.actionFailure:
        _showSnackBar(state.errorMessage ?? '');
      default:
        break;
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Your edits to this note will be lost.',
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard && mounted) _backToList();
  }

  Future<void> _confirmDelete() async {
    final cubit = context.read<NoteEditorCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete this note?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _listener,
      builder: (context, state) {
        final cubit = context.read<NoteEditorCubit>();
        final saving = state.status == NoteEditorStatus.saving;
        final done =
            state.status == NoteEditorStatus.saved ||
            state.status == NoteEditorStatus.deleted;
        final editing = switch (state.status) {
          NoteEditorStatus.initial ||
          NoteEditorStatus.loading ||
          NoteEditorStatus.loadFailure ||
          NoteEditorStatus.notFound => false,
          _ => true,
        };
        final noteId = widget.noteId;

        return PopScope(
          canPop: !state.isDirty || done,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscard();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(state.isNew ? 'New note' : 'Edit note'),
              actions: [
                if (editing && noteId != null) ...[
                  // Study works on the saved note, so unsaved edits must be
                  // saved first.
                  IconButton(
                    tooltip: state.isDirty ? _saveToStudyHint : 'Study',
                    icon: const Icon(Icons.auto_awesome_outlined),
                    onPressed: saving || state.isDirty
                        ? null
                        : () => context.push(
                            AppRoutes.study(widget.subjectId, noteId),
                          ),
                  ),
                  IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: saving ? null : _confirmDelete,
                  ),
                ],
                if (editing)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: saving
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : TextButton(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              cubit.save();
                            },
                            child: const Text('Save'),
                          ),
                  ),
              ],
            ),
            body: switch (state.status) {
              NoteEditorStatus.initial ||
              NoteEditorStatus.loading ||
              NoteEditorStatus.notFound => const Center(
                child: CircularProgressIndicator(),
              ),
              NoteEditorStatus.loadFailure => ErrorRetryView(
                message: state.errorMessage ?? '',
                onRetry: () => cubit.start(
                  subjectId: widget.subjectId,
                  noteId: widget.noteId,
                ),
              ),
              _ => _NoteForm(
                title: _title,
                content: _content,
                state: state,
                enabled: !saving && !done,
              ),
            },
          ),
        );
      },
    );
  }
}

class _NoteForm extends StatelessWidget {
  const _NoteForm({
    required this.title,
    required this.content,
    required this.state,
    required this.enabled,
  });

  final TextEditingController title;
  final TextEditingController content;
  final NoteEditorState state;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NoteEditorCubit>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!state.isNew && state.isDirty) ...[
          const _SaveToStudyHint(),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: title,
          enabled: enabled,
          autofocus: state.isNew,
          maxLength: NoteRules.maxTitleLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onChanged: cubit.titleChanged,
          decoration: InputDecoration(
            labelText: 'Title',
            errorText: state.titleError,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: content,
          enabled: enabled,
          minLines: 12,
          maxLines: null,
          maxLength: NoteRules.maxContentLength,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: cubit.contentChanged,
          decoration: InputDecoration(
            labelText: 'Content',
            alignLabelWithHint: true,
            errorText: state.contentError,
          ),
        ),
      ],
    );
  }
}

/// Why *Study* is disabled: it works on the saved note (F2 AC12).
class _SaveToStudyHint extends StatelessWidget {
  const _SaveToStudyHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.secondary;
    return Row(
      children: [
        Icon(Icons.info_outline, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _saveToStudyHint,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
