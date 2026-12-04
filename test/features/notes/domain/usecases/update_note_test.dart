import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/update_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late UpdateNote updateNote;

  setUp(() {
    repository = MockNotesRepository();
    updateNote = UpdateNote(repository);
  });

  test('updates the note with a trimmed title', () async {
    when(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Limits',
        content: 'New body',
      ),
    ).thenAnswer((_) async {});

    await updateNote(
      subjectId: 's1',
      noteId: 'n1',
      title: 'Limits ',
      content: 'New body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Limits',
        content: 'New body',
      ),
    ).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () => updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Limits',
        content: '',
      ),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('throws ValidationFailure for content over 20 000 chars, no call', () {
    expect(
      () => updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Limits',
        content: 'a' * 20001,
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });
}
