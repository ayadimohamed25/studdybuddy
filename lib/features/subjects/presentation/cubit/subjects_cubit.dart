import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countSubjectNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountSubjectNotes _countSubjectNotes;

  StreamSubscription<List<Subject>>? _subscription;

  /// Follows the live list. Also used by the retry button.
  void load() {
    unawaited(_subscription?.cancel());
    emit(const SubjectsState(status: SubjectsStatus.loading));
    _subscription = _watchSubjects().listen(
      (subjects) => emit(
        SubjectsState(status: SubjectsStatus.success, subjects: subjects),
      ),
      onError: (Object error) => emit(
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: _messageOf(error),
        ),
      ),
    );
  }

  // The list updates itself through the stream, so actions emit only errors.

  Future<void> create({required String name, required int colorValue}) =>
      _run(() => _createSubject(name: name, colorValue: colorValue));

  Future<void> rename({required String subjectId, required String name}) =>
      _run(() => _renameSubject(subjectId: subjectId, name: name));

  Future<void> delete(String subjectId) =>
      _run(() => _deleteSubject(subjectId));

  /// Notes in the subject, for the delete confirmation; `null` on error.
  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countSubjectNotes(subjectId);
    } on Failure catch (failure) {
      _actionFailed(failure);
      return null;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Failure catch (failure) {
      _actionFailed(failure);
    }
  }

  void _actionFailed(Failure failure) {
    if (isClosed) return;
    emit(state.copyWith(actionError: failure.message));
  }

  String _messageOf(Object error) =>
      error is Failure ? error.message : 'Something went wrong. Try again.';

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
