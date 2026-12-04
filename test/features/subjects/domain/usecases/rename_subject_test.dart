import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/rename_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject renameSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    renameSubject = RenameSubject(repository);
  });

  test('renames with a trimmed name', () async {
    when(
      () => repository.renameSubject(subjectId: 's1', name: 'Networks'),
    ).thenAnswer((_) async {});

    await renameSubject(subjectId: 's1', name: ' Networks ');

    verify(
      () => repository.renameSubject(subjectId: 's1', name: 'Networks'),
    ).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => renameSubject(subjectId: 's1', name: 'Networks'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('throws ValidationFailure for a 41-character name, no call', () {
    expect(
      () => renameSubject(subjectId: 's1', name: 'a' * 41),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    );
  });
}
