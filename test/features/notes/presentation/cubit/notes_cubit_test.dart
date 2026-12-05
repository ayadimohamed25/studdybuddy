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

  group('subject actions', () {
    const loading = NotesState(status: NotesStatus.loading);
    const offline = NetworkFailure('Go online to delete a subject');

    // The actions work on the subject passed to load().
    void stubQuietStreams() {
      when(
        () => watchSubjects(),
      ).thenAnswer((_) => const Stream<List<Subject>>.empty());
      when(
        () => watchNotes('s1'),
      ).thenAnswer((_) => const Stream<List<Never>>.empty());
    }

    blocTest<NotesCubit, NotesState>(
      'renameSubject renames the loaded subject and emits no error',
      setUp: () {
        stubQuietStreams();
        when(
          () => renameSubject(subjectId: 's1', name: 'Calculus'),
        ).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        await cubit.renameSubject('Calculus');
      },
      expect: () => const [loading],
      verify: (_) => verify(
        () => renameSubject(subjectId: 's1', name: 'Calculus'),
      ).called(1),
    );

    blocTest<NotesCubit, NotesState>(
      'renameSubject emits an action error when it fails',
      setUp: () {
        stubQuietStreams();
        when(
          () => renameSubject(
            subjectId: any(named: 'subjectId'),
            name: any(named: 'name'),
          ),
        ).thenThrow(const ValidationFailure('Name is required'));
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        await cubit.renameSubject(' ');
      },
      expect: () => const [
        loading,
        NotesState(
          status: NotesStatus.loading,
          actionError: 'Name is required',
        ),
      ],
    );

    blocTest<NotesCubit, NotesState>(
      'deleteSubject returns true so the page can leave',
      setUp: () {
        stubQuietStreams();
        when(() => deleteSubject('s1')).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        expect(await cubit.deleteSubject(), isTrue);
      },
      expect: () => const [loading],
      verify: (_) => verify(() => deleteSubject('s1')).called(1),
    );

    blocTest<NotesCubit, NotesState>(
      'deleteSubject returns false and shows the error when offline',
      setUp: () {
        stubQuietStreams();
        when(() => deleteSubject(any())).thenThrow(offline);
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        expect(await cubit.deleteSubject(), isFalse);
      },
      expect: () => [
        loading,
        NotesState(status: NotesStatus.loading, actionError: offline.message),
      ],
    );

    blocTest<NotesCubit, NotesState>(
      'countNotes returns the number of notes of the loaded subject',
      setUp: () {
        stubQuietStreams();
        when(() => countSubjectNotes('s1')).thenAnswer((_) async => 3);
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        expect(await cubit.countNotes(), 3);
      },
      expect: () => const [loading],
    );

    blocTest<NotesCubit, NotesState>(
      'countNotes returns null and shows the error when it fails',
      setUp: () {
        stubQuietStreams();
        when(
          () => countSubjectNotes(any()),
        ).thenThrow(const NetworkFailure('No connection. Try again.'));
      },
      build: build,
      act: (cubit) async {
        cubit.load('s1');
        expect(await cubit.countNotes(), isNull);
      },
      expect: () => const [
        loading,
        NotesState(
          status: NotesStatus.loading,
          actionError: 'No connection. Try again.',
        ),
      ],
    );
  });
}
