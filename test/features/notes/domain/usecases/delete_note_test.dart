import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/delete_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late DeleteNote deleteNote;

  setUp(() {
    repository = MockNotesRepository();
    deleteNote = DeleteNote(repository);
  });

  test('deletes the note through the repository', () async {
    when(
      () => repository.deleteNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async {});

    await deleteNote(subjectId: 's1', noteId: 'n1');

    verify(
      () => repository.deleteNote(subjectId: 's1', noteId: 'n1'),
    ).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => deleteNote(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
