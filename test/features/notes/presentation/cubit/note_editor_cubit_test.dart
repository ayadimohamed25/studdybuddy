import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studdybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studdybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studdybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/note_editor_state.dart';

import '../../helpers.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit build() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  const filled = NoteEditorState(
    status: NoteEditorStatus.ready,
    title: 'Limits',
    content: 'Body',
  );

  void stubCreate() => when(
    () => createNote(
      subjectId: any(named: 'subjectId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  ).thenAnswer((_) async {});

  group('start', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'a new note starts ready and empty',
      build: build,
      act: (cubit) => cubit.start(subjectId: 's1'),
      expect: () => const [NoteEditorState(status: NoteEditorStatus.ready)],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'an existing note emits [loading, ready] with its title and content',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'n1'),
      ).thenAnswer((_) async => tNote),
      build: build,
      act: (cubit) => cubit.start(subjectId: 's1', noteId: 'n1'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.loading, isNew: false),
        NoteEditorState(
          status: NoteEditorStatus.ready,
          isNew: false,
          title: tNote.title,
          content: tNote.content,
          originalTitle: tNote.title,
          originalContent: tNote.content,
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'a deleted note emits notFound with "This note was deleted"',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'gone'),
      ).thenThrow(const NotFoundFailure('This note was deleted')),
      build: build,
      act: (cubit) => cubit.start(subjectId: 's1', noteId: 'gone'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading, isNew: false),
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          isNew: false,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'any other load error emits loadFailure with its message (retry)',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'n1'),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      act: (cubit) => cubit.start(subjectId: 's1', noteId: 'n1'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading, isNew: false),
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          isNew: false,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save an existing note', () {
    final loaded = NoteEditorState(
      status: NoteEditorStatus.ready,
      isNew: false,
      title: tNote.title,
      content: tNote.content,
      originalTitle: tNote.title,
      originalContent: tNote.content,
    );

    void stubLoad() => when(
      () => getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => tNote);

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, saved] and calls UpdateNote, not CreateNote',
      setUp: () {
        stubLoad();
        when(
          () => updateNote(
            subjectId: 's1',
            noteId: 'n1',
            title: 'Limits 2',
            content: tNote.content,
          ),
        ).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1', noteId: 'n1');
        cubit.titleChanged('Limits 2');
        await cubit.save();
      },
      skip: 3,
      expect: () => [
        loaded.copyWith(status: NoteEditorStatus.saving, title: 'Limits 2'),
        loaded.copyWith(
          status: NoteEditorStatus.saved,
          title: 'Limits 2',
          originalTitle: 'Limits 2',
        ),
      ],
      verify: (_) => verifyNever(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, actionFailure] and keeps the text when UpdateNote fails',
      setUp: () {
        stubLoad();
        when(
          () => updateNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
            title: any(named: 'title'),
            content: any(named: 'content'),
          ),
        ).thenThrow(const AuthFailure('You are signed out. Sign in again.'));
      },
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1', noteId: 'n1');
        cubit.titleChanged('Limits 2');
        await cubit.save();
      },
      skip: 3,
      expect: () => [
        loaded.copyWith(status: NoteEditorStatus.saving, title: 'Limits 2'),
        loaded.copyWith(
          status: NoteEditorStatus.actionFailure,
          title: 'Limits 2',
          errorMessage: 'You are signed out. Sign in again.',
        ),
      ],
    );
  });

  group('delete', () {
    void stubLoad() => when(
      () => getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => tNote);

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, deleted] and deletes the note',
      setUp: () {
        stubLoad();
        when(
          () => deleteNote(subjectId: 's1', noteId: 'n1'),
        ).thenAnswer((_) async {});
      },
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1', noteId: 'n1');
        await cubit.delete();
      },
      skip: 2,
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.saving,
        ),
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.deleted,
        ),
      ],
      verify: (_) =>
          verify(() => deleteNote(subjectId: 's1', noteId: 'n1')).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, actionFailure] with the message when delete fails',
      setUp: () {
        stubLoad();
        when(
          () => deleteNote(
            subjectId: any(named: 'subjectId'),
            noteId: any(named: 'noteId'),
          ),
        ).thenThrow(const NetworkFailure('No connection. Try again.'));
      },
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1', noteId: 'n1');
        await cubit.delete();
      },
      skip: 2,
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.saving,
        ),
        isA<NoteEditorState>()
            .having((s) => s.status, 'status', NoteEditorStatus.actionFailure)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              'No connection. Try again.',
            ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'does nothing for a new note (nothing to delete)',
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1');
        await cubit.delete();
      },
      expect: () => const [NoteEditorState(status: NoteEditorStatus.ready)],
      verify: (_) => verifyNever(
        () => deleteNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ),
    );
  });

  group('save', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, saved] when a new note is created',
      setUp: stubCreate,
      build: build,
      seed: () => filled,
      act: (cubit) async {
        await cubit.start(subjectId: 's1');
        cubit
          ..titleChanged('Limits')
          ..contentChanged('Body');
        await cubit.save();
      },
      skip: 3,
      expect: () => const [
        NoteEditorState(
          status: NoteEditorStatus.saving,
          title: 'Limits',
          content: 'Body',
        ),
        NoteEditorState(
          status: NoteEditorStatus.saved,
          title: 'Limits',
          content: 'Body',
          originalTitle: 'Limits',
          originalContent: 'Body',
        ),
      ],
      verify: (_) => verify(
        () => createNote(subjectId: 's1', title: 'Limits', content: 'Body'),
      ).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'shows the title error and makes no call when the title is empty',
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1');
        await cubit.save();
      },
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.ready),
        NoteEditorState(
          status: NoteEditorStatus.ready,
          titleError: 'Title is required',
        ),
      ],
      verify: (_) => verifyNever(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, actionFailure] when the repository fails',
      setUp: () => when(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenThrow(const AuthFailure('You are signed out. Sign in again.')),
      build: build,
      act: (cubit) async {
        await cubit.start(subjectId: 's1');
        cubit.titleChanged('Limits');
        await cubit.save();
      },
      skip: 2,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, title: 'Limits'),
        NoteEditorState(
          status: NoteEditorStatus.actionFailure,
          title: 'Limits',
          errorMessage: 'You are signed out. Sign in again.',
        ),
      ],
    );
  });

  group('isDirty', () {
    test('is false until the text differs from the saved note', () {
      const state = NoteEditorState(
        title: 'Limits',
        content: 'Body',
        originalTitle: 'Limits',
        originalContent: 'Body',
      );

      expect(state.isDirty, isFalse);
      expect(state.copyWith(content: 'Body!').isDirty, isTrue);
    });
  });
}
