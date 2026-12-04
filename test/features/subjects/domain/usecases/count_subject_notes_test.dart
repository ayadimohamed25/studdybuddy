import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/count_subject_notes.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late CountSubjectNotes countSubjectNotes;

  setUp(() {
    repository = MockSubjectsRepository();
    countSubjectNotes = CountSubjectNotes(repository);
  });

  test('returns the number of notes in the subject', () async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 3);

    expect(await countSubjectNotes('s1'), 3);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.countNotes(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => countSubjectNotes('s1'), throwsA(isA<NetworkFailure>()));
  });
}
