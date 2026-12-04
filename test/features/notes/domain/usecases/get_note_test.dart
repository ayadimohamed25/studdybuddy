import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/get_note.dart';

import '../../helpers.dart';

void main() {
  late MockNotesRepository repository;
  late GetNote getNote;

  setUp(() {
    repository = MockNotesRepository();
    getNote = GetNote(repository);
  });

  test('returns the note', () async {
    when(
      () => repository.getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => tNote);

    expect(await getNote(subjectId: 's1', noteId: 'n1'), tNote);
  });

  test('rethrows NotFoundFailure when the note was deleted', () {
    when(
      () => repository.getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () => getNote(subjectId: 's1', noteId: 'gone'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
