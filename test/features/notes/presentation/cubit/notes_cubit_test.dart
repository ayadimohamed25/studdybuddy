import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studdybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/watch_subjects.dart';

import '../../../subjects/helpers.dart';
import '../../helpers.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockWatchNotes extends Mock implements WatchNotes {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockWatchNotes watchNotes;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountSubjectNotes countSubjectNotes;

  setUp(() {
    watchSubjects = MockWatchSubjects();
    watchNotes = MockWatchNotes();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countSubjectNotes = MockCountSubjectNotes();
  });

  NotesCubit build() => NotesCubit(
    watchSubjects,
    watchNotes,
    renameSubject,
    deleteSubject,
    countSubjectNotes,
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, success] with the notes of the subject',
    setUp: () {
      when(
        () => watchSubjects(),
      ).thenAnswer((_) => const Stream<List<Subject>>.empty());
      when(() => watchNotes('s1')).thenAnswer((_) => Stream.value([tNote]));
    },
    build: build,
    act: (cubit) => cubit.load('s1'),
    expect: () => [
      const NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.success, notes: [tNote]),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, failure] when the notes stream fails',
    setUp: () {
      when(
        () => watchSubjects(),
      ).thenAnswer((_) => const Stream<List<Subject>>.empty());
      when(() => watchNotes('s1')).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      );
    },
    build: build,
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'picks its subject out of the subjects stream for the app bar',
    setUp: () {
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([tSubject]));
      when(
        () => watchNotes('s1'),
      ).thenAnswer((_) => const Stream<List<Never>>.empty());
    },
    build: build,
    act: (cubit) => cubit.load('s1'),
    expect: () => [
      const NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.loading, subject: tSubject),
    ],
  );
}
