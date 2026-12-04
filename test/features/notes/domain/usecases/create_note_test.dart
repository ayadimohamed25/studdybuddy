import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/create_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late CreateNote createNote;

  setUp(() {
    repository = MockNotesRepository();
    createNote = CreateNote(repository);
  });

  test('creates the note with a trimmed title', () async {
    when(
      () => repository.createNote(
        subjectId: 's1',
        title: 'Limits',
        content: 'Body',
      ),
    ).thenAnswer((_) async {});

    await createNote(subjectId: 's1', title: ' Limits ', content: 'Body');

    verify(
      () => repository.createNote(
        subjectId: 's1',
        title: 'Limits',
        content: 'Body',
      ),
    ).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenThrow(const AuthFailure('You are signed out. Sign in again.'));

    expect(
      () => createNote(subjectId: 's1', title: 'Limits', content: ''),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure without a title, no call', () {
    expect(
      () => createNote(subjectId: 's1', title: ' ', content: 'Body'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });
}
