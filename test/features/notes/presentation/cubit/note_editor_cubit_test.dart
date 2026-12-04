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
