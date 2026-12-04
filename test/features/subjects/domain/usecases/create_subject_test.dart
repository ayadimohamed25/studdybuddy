import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/subjects/domain/usecases/create_subject.dart';

import '../../helpers.dart';

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject createSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    createSubject = CreateSubject(repository);
  });

  test('creates the subject with a trimmed name', () async {
    when(
      () => repository.createSubject(name: 'Algebra', colorValue: tColor),
    ).thenAnswer((_) async {});

    await createSubject(name: '  Algebra ', colorValue: tColor);

    verify(
      () => repository.createSubject(name: 'Algebra', colorValue: tColor),
    ).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenThrow(const AuthFailure('You are signed out. Sign in again.'));

    expect(
      () => createSubject(name: 'Algebra', colorValue: tColor),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure for a blank name or unknown color', () {
    expect(
      () => createSubject(name: '  ', colorValue: tColor),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      () => createSubject(name: 'Algebra', colorValue: 0xFF000000),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });
}
