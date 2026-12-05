import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studdybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studdybuddy/features/subjects/presentation/cubit/subjects_state.dart';

import '../../helpers.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountSubjectNotes countSubjectNotes;

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countSubjectNotes = MockCountSubjectNotes();
  });

  SubjectsCubit build() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    deleteSubject,
    countSubjectNotes,
  );

  final loaded = SubjectsState(
    status: SubjectsStatus.success,
    subjects: [tSubject],
  );

  group('load', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] with the subjects from the stream',
      setUp: () => when(
        () => watchSubjects(),
      ).thenAnswer((_) => Stream.value([tSubject])),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        loaded,
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, failure] when the stream fails',
      setUp: () => when(() => watchSubjects()).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      ),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        SubjectsState(status: SubjectsStatus.loading),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('actions', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'create calls CreateSubject and emits nothing (the stream updates)',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenAnswer((_) async {}),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.create(name: 'Networks', colorValue: tColor),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(
        () => createSubject(name: 'Networks', colorValue: tColor),
      ).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits an action error and keeps the list when delete fails',
      setUp: () => when(
        () => deleteSubject(any()),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.delete('s1'),
      expect: () => [
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject],
          actionError: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits an action error and keeps the list when create fails',
      setUp: () => when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(const ValidationFailure('Name is required')),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.create(name: ' ', colorValue: tColor),
      expect: () => [
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject],
          actionError: 'Name is required',
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'rename calls RenameSubject and emits nothing (the stream updates)',
      setUp: () => when(
        () => renameSubject(subjectId: 's1', name: 'Calculus'),
      ).thenAnswer((_) async {}),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.rename(subjectId: 's1', name: 'Calculus'),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(
        () => renameSubject(subjectId: 's1', name: 'Calculus'),
      ).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits an action error and keeps the list when rename fails',
      setUp: () => when(
        () => renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenThrow(const ValidationFailure('Name is required')),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.rename(subjectId: 's1', name: ' '),
      expect: () => [
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject],
          actionError: 'Name is required',
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'delete calls DeleteSubject and emits nothing (the stream updates)',
      setUp: () => when(() => deleteSubject('s1')).thenAnswer((_) async {}),
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.delete('s1'),
      expect: () => const <SubjectsState>[],
      verify: (_) => verify(() => deleteSubject('s1')).called(1),
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'countNotes returns the count',
      setUp: () =>
          when(() => countSubjectNotes('s1')).thenAnswer((_) async => 4),
      build: build,
      act: (cubit) async => expect(await cubit.countNotes('s1'), 4),
      expect: () => const <SubjectsState>[],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'countNotes returns null and emits an action error when it fails',
      setUp: () => when(
        () => countSubjectNotes(any()),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => loaded,
      act: (cubit) async => expect(await cubit.countNotes('s1'), isNull),
      expect: () => [
        SubjectsState(
          status: SubjectsStatus.success,
          subjects: [tSubject],
          actionError: 'No connection. Try again.',
        ),
      ],
    );
  });
}
