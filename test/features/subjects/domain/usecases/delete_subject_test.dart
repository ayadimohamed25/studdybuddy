import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/delete_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late DeleteSubject deleteSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    deleteSubject = DeleteSubject(repository);
  });

  test('deletes the subject through the repository', () async {
    when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});

    await deleteSubject('s1');

    verify(() => repository.deleteSubject('s1')).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.deleteSubject(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => deleteSubject('s1'), throwsA(isA<NetworkFailure>()));
  });
}
