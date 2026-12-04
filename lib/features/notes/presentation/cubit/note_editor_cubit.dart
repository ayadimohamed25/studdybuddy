import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import '../../domain/validation/note_rules.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  late String _subjectId;
  String? _noteId;

  /// Opens a new note, or loads the existing note [noteId].
  Future<void> start({required String subjectId, String? noteId}) async {
    _subjectId = subjectId;
    _noteId = noteId;
    if (noteId == null) {
      emit(const NoteEditorState(status: NoteEditorStatus.ready));
      return;
    }

    emit(const NoteEditorState(status: NoteEditorStatus.loading, isNew: false));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.ready,
          isNew: false,
          title: note.title,
          content: note.content,
          originalTitle: note.title,
          originalContent: note.content,
        ),
      );
    } on NotFoundFailure {
      if (isClosed) return;
      emit(
        const NoteEditorState(
          status: NoteEditorStatus.notFound,
          isNew: false,
          errorMessage: 'This note was deleted',
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          isNew: false,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void titleChanged(String title) =>
      emit(state.copyWith(status: NoteEditorStatus.ready, title: title));

  void contentChanged(String content) =>
      emit(state.copyWith(status: NoteEditorStatus.ready, content: content));

  Future<void> save() async {
    final titleError = NoteRules.title(state.title);
    final contentError = NoteRules.content(state.content);
    if (titleError != null || contentError != null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          titleError: titleError,
          contentError: contentError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      final noteId = _noteId;
      if (noteId == null) {
        await _createNote(
          subjectId: _subjectId,
          title: state.title,
          content: state.content,
        );
      } else {
        await _updateNote(
          subjectId: _subjectId,
          noteId: noteId,
          title: state.title,
          content: state.content,
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.saved,
          originalTitle: state.title,
          originalContent: state.content,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.actionFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> delete() async {
    final noteId = _noteId;
    if (noteId == null) return;
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: _subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.actionFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
