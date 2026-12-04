import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/domain/usecases/count_subject_notes.dart';
import '../../../subjects/domain/usecases/delete_subject.dart';
import '../../../subjects/domain/usecases/rename_subject.dart';
import '../../../subjects/domain/usecases/watch_subjects.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(
    this._watchSubjects,
    this._watchNotes,
    this._renameSubject,
    this._deleteSubject,
    this._countSubjectNotes,
  ) : super(const NotesState());

  final WatchSubjects _watchSubjects;
  final WatchNotes _watchNotes;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountSubjectNotes _countSubjectNotes;

  late String _subjectId;
  StreamSubscription<List<Note>>? _notesSubscription;
  StreamSubscription<List<Subject>>? _subjectsSubscription;

  /// Follows the notes and the subject itself. Also used by retry.
  void load(String subjectId) {
    _subjectId = subjectId;
    unawaited(_notesSubscription?.cancel());
    unawaited(_subjectsSubscription?.cancel());
    emit(NotesState(status: NotesStatus.loading, subject: state.subject));

    // The subject comes from the subjects stream, so its name shows on a
    // direct link and follows a rename. Errors are left to the notes stream.
    _subjectsSubscription = _watchSubjects().listen((subjects) {
      final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
      emit(_copy(subject: subject));
    }, onError: (Object _) {});

    _notesSubscription = _watchNotes(subjectId).listen(
      (notes) => emit(
        NotesState(
          status: NotesStatus.success,
          notes: notes,
          subject: state.subject,
        ),
      ),
      onError: (Object error) => emit(
        NotesState(
          status: NotesStatus.failure,
          subject: state.subject,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  Future<void> renameSubject(String name) =>
      _run(() => _renameSubject(subjectId: _subjectId, name: name));

  /// Returns `true` once the delete is under way, so the page can leave.
  Future<bool> deleteSubject() => _run(() => _deleteSubject(_subjectId));

  /// Notes in the subject, for the delete confirmation; `null` on error.
  Future<int?> countNotes() async {
    try {
      return await _countSubjectNotes(_subjectId);
    } on Failure catch (failure) {
      _actionFailed(failure);
      return null;
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Failure catch (failure) {
      _actionFailed(failure);
      return false;
    }
  }

  void _actionFailed(Failure failure) {
    if (isClosed) return;
    emit(_copy(subject: state.subject, actionError: failure.message));
  }

  NotesState _copy({Subject? subject, String? actionError}) => NotesState(
    status: state.status,
    notes: state.notes,
    subject: subject,
    errorMessage: state.errorMessage,
    actionError: actionError,
  );

  @override
  Future<void> close() async {
    await _notesSubscription?.cancel();
    await _subjectsSubscription?.cancel();
    return super.close();
  }
}
